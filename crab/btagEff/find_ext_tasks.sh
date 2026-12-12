#!/bin/bash
# Print the rows of the _ext datasets that belong to the background rows of samples_btagEff.txt. An _ext dataset
# is an extension of the same sample (same primary dataset and campaign, more events), so with whole datasets it
# is run as well. Nothing is submitted and the task list is not changed.
#
#   ./find_ext_tasks.sh              all background rows
#   ./find_ext_tasks.sh rec.txt      also append "era group runType nFiles nEvents dataset" to rec.txt
#
# For every background row it asks DAS for /<primary>/<campaign>-*_ext*/MINIAODSIM and prints one row per dataset
#   era  group  <runType>_ext<N>  nFiles  dataset
# with nFiles = number of files of the whole dataset. Datasets with 0 events are reported on stderr and left out;
# rows that are already in the list are skipped. Run after cmsenv and with a valid grid proxy.
set -u
cd "$(dirname "$0")"
RECORD=${1:-}
LIST=samples_btagEff.txt
rows=$(mktemp); rec=$(mktemp); trap 'rm -f $rows $rec' EXIT
while read era group runType nFiles dataset; do
  [ "$group" = "SuuToChiChi" ] && continue
  case "$runType" in *_ext[0-9]*) continue ;; esac
  primary=$(echo $dataset | cut -d/ -f2)
  campaign=$(echo $dataset | cut -d/ -f3); campaign=${campaign%%-*}
  found=$(dasgoclient -query="dataset dataset=/$primary/$campaign-*_ext*/MINIAODSIM" < /dev/null) || { echo "ERROR: DAS query failed for $primary $era" >&2; exit 1; }
  for d in $found; do
    grep -q " $d\$" $LIST && continue
    ext=$(echo $d | cut -d/ -f3 | sed -n 's/.*_\(ext[0-9]*\)-v[0-9]*$/\1/p')
    [ -n "$ext" ] || { echo "ERROR: no ext tag in $d" >&2; exit 1; }
    summary=$(dasgoclient -query="summary dataset=$d" < /dev/null) || { echo "ERROR: DAS summary failed for $d" >&2; exit 1; }
    nf=$(echo "$summary" | grep -o '"\(nfiles\|num_file\)":[0-9]*' | head -1 | cut -d: -f2)
    ne=$(echo "$summary" | grep -o '"\(nevents\|num_event\)":[0-9]*' | head -1 | cut -d: -f2)
    [ -n "$nf" ] && [ -n "$ne" ] || { echo "ERROR: cannot read the DAS summary of $d: $summary" >&2; exit 1; }
    [ "$ne" -gt 0 ] && [ "$nf" -gt 0 ] || { echo "0 events, left out: $d" >&2; continue; }
    printf "%-9s %-8s %-44s %5d  %s\n" $era $group ${runType}_$ext $nf $d >> $rows
    echo "$era $group ${runType}_$ext $nf $ne $d" >> $rec
  done
done < <(grep -v '^ *#' $LIST | grep -v '^ *$')
dup=$(awk '{print $1, $3}' $rows | sort | uniq -d)
[ -z "$dup" ] || { echo "ERROR: more than one dataset for (era runType):" >&2; echo "$dup" >&2; exit 1; }
[ -n "$RECORD" ] && cat $rec >> "$RECORD"
cat $rows
