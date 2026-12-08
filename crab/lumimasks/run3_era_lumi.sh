#!/usr/bin/env bash
# Integrated recorded luminosity on lxplus for the Suu Run 3 selections.
# Run in the directory containing golden_202{2,3,4}.json and normtag_PHYSICS.json:
#   bash run3_era_lumi.sh
# Missing inputs are copied from the CMS certification/BRIL areas on lxplus.
# For a repeat run, cd into a previous output directory and rerun this script.
# The saved DAS responses, masks and normtag make the input choices reproducible.
# This computes full-era certified luminosity. If your processing missed sections
# or your trigger was prescaled, calculate the luminosity for that coverage.
set -eo pipefail
export LC_ALL=C
fail() { echo "$*" >&2; exit 1; }

out=$(mktemp -d "$PWD/run3_lumi_XXXXXXXX")
echo "Results directory: $out"
cert=/eos/user/c/cmsdqm/www/CAF/certification
bril=/cvmfs/cms-bril.cern.ch/cms-lumi-pog

copy_input() {
    local name=$1 fallback=$2
    if [[ -r "$name" ]]; then
        cp -- "$name" "$out/$name"
    elif [[ -r "$fallback" ]]; then
        cp -- "$fallback" "$out/$name"
    else
        fail "Missing $name. Place it in $PWD or check access to $fallback."
    fi
}
copy_input golden_2022.json "$cert/Collisions22/Cert_Collisions2022_355100_362760_Golden.json"
copy_input golden_2023.json "$cert/Collisions23/Cert_Collisions2023_366442_370790_Golden.json"
copy_input golden_2024.json "$cert/Collisions24/Cert_Collisions2024_378981_386951_Golden.json"
copy_input normtag_PHYSICS.json "$bril/Normtags/normtag_PHYSICS.json"
(cd "$out" && sha256sum golden_*.json normtag_PHYSICS.json > inputs.sha256)

# A cached DAS error can be plain text even with a .json extension.
first_run() {
    jq -er --argjson lo "$2" --argjson hi "$3" '
      [.[] | .run[]? | .run_number | .. | scalars | tonumber?
       | select(. >= $lo and . <= $hi)] | min // empty
    ' "$1"
}
# If any lookup needs DAS, initialize the CMS client and grid proxy once.
setup_das() {
    if ! command -v dasgoclient >/dev/null; then
        source /cvmfs/cms.cern.ch/cmsset_default.sh
    fi
    if ! voms-proxy-info -exists -valid 0:05 >/dev/null 2>&1; then
        voms-proxy-init -voms cms -rfc
    fi
    X509_USER_PROXY=$(voms-proxy-info -path)
    export X509_USER_PROXY
}
das_ready=0
era_start() {
    local tag=$1 ds=$2 lo=$3 hi=$4 file="das_$1.json"
    if [[ -s "$file" ]] && first_run "$file" "$lo" "$hi" >/dev/null 2>&1; then
        cp -- "$file" "$out/$file"
    else
        if (( ! das_ready )); then setup_das; das_ready=1; fi
        dasgoclient -query="run dataset=$ds" -json > "$out/$file"
    fi
    local start
    start=$(first_run "$out/$file" "$lo" "$hi") ||
        fail "No valid run for $ds. Inspect $out/$file and your CMS proxy."
    printf '%s\t%s\t%s\n' "$tag" "$ds" "$start" >> "$out/das_boundaries.tsv"
    # Store the result in the caller's variable (four-digit year plus era letter).
    printf -v "first$tag" '%s' "$start"
}
era_start 2023C /JetMET0/Run2023C-v1/RAW 366000 370790
era_start 2023D /JetMET0/Run2023D-v1/RAW 366000 370790
era_start 2024C /JetMET0/Run2024C-v1/RAW 378000 386951
(( first2023C < first2023D )) || fail "Inconsistent 2023 DAS boundaries."

shopt -s expand_aliases
if ! type brilcalc >/dev/null 2>&1 && [[ -r "$bril/brilws-docker/brilws-env" ]]; then
    source "$bril/brilws-docker/brilws-env"
fi
type brilcalc >/dev/null 2>&1 || fail "Set up brilcalc on lxplus, then rerun."
cd "$out"
printf 'era\tbegin_run\tend_run\trecorded_fb_inverse\trecorded_pb_inverse\n' > summary.partial.tsv

era_lumi() {
    local era=$1 year=$2 lo=$3 hi=$4 mask="mask_$1.json" log="lumi_$1.txt"
    # Restrict only run keys. Keep every certified lumisection interval intact.
    jq -e --argjson lo "$lo" --argjson hi "$hi" '
      with_entries(select((.key|tonumber) as $r | $r >= $lo and $r <= $hi))
      | select(length > 0)
    ' "golden_$year.json" > "$mask" || fail "Invalid or empty mask for $era."
    echo "Calculating $era ($lo to $hi)"
    brilcalc lumi -b "STABLE BEAMS" --normtag normtag_PHYSICS.json \
        -i "$mask" -u /fb > "$log" 2>&1 || { cat "$log" >&2; return 1; }
    # Look up the recorded column by its header in the BRIL summary table.
    awk -F'|' -v era="$era" -v lo="$lo" -v hi="$hi" '
      /totrecorded\(\/fb\)/ {
        for (i=1; i<=NF; i++) if ($i ~ /totrecorded\(\/fb\)/) col=i
        next
      }
      col && $2 ~ /^[[:space:]]*[0-9]+[[:space:]]*$/ {
        fb=$col; gsub(/[[:space:]]/, "", fb)
        if (fb !~ /^[0-9]+([.][0-9]+)?$/ || fb+0 <= 0) exit 1
        printf "%s\t%d\t%d\t%s\t%.6f\n", era, lo, hi, fb, 1000*fb
        found=1; exit
      }
      END { if (!found) exit 1 }
    ' "$log" >> summary.partial.tsv || fail "Missing recorded total in $out/$log."
    if grep -q '#Check JSON:' "$log"; then
        echo "BRIL JSON diagnostics for $era:" >&2
        sed -n '/#Check JSON:/,$p' "$log" >&2
    fi
}

# Start with the first certified 2022C run. The first certified E run is 359022.
era_lumi 2022     2022 355862       359021
era_lumi 2022EE   2022 359022       362760
era_lumi 2023     2023 "$first2023C" "$((first2023D-1))"
era_lumi 2023BPix 2023 "$first2023D" 370790
era_lumi 2024     2024 "$first2024C" 386951
mv summary.partial.tsv summary.tsv
cat summary.tsv
echo "Masks, inputs, full brilcalc logs and summary.tsv are in $out."
