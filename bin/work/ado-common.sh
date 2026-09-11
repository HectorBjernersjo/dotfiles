# Delad kod för ado-*-scripten. Sourcas, körs inte.
#
# Scripten är den enda vägen agenter ska ha till az boards och pipelines. De läser bara
# de fält vi själva skriver och loggarna från pipelinesen i pipeline_name.
set -euo pipefail

ORG=https://dev.azure.com/FlexApplications
PROJECT=HRM
# Boardspecifikt fält för swimlane på Team Employee-boarden.
LANE_FIELD=WEF_DBFC1F02BB3C4325824FAA331A6EAFE7_Kanban.Lane

# PAT:en ligger i ~/.zshrc.local och finns inte i icke-interaktiva shells.
if [ -z "${AZURE_WORK_ITEMS_PAT:-}" ]; then
  AZURE_WORK_ITEMS_PAT=$(zsh -c 'source ~/.zshrc.local >/dev/null 2>&1; echo -n $AZURE_WORK_ITEMS_PAT')
fi
if [ -z "$AZURE_WORK_ITEMS_PAT" ]; then
  echo "Hittar ingen AZURE_WORK_ITEMS_PAT (i miljön eller ~/.zshrc.local). Har PAT:en gått ut?" >&2
  exit 1
fi
export AZURE_DEVOPS_EXT_PAT=$AZURE_WORK_ITEMS_PAT

story_flags_help() {
  cat >&2 <<'EOF2'
  --title "..."
  --description "<div>...</div>"
  --acceptance "<div>...</div>"
  --classification standard|normal|emergency|no   (Change Classification)
  --risk-impact N --risk-likelihood N --risk-comment "<div>...</div>"
  --release-note-header "..." --release-note-text "<div>...</div>"
  --no-release-note
Text-fälten är HTML-fält i DevOps: skicka HTML (<div>, <br>, <ul>) för radbrytningar.
EOF2
}

# Total risk (impact × likelihood) → risknivån i Risk-fältet.
risk_level() {
  local total=$(( $1 * $2 ))
  if   [ "$total" -le 3 ];  then echo "3 - Low"
  elif [ "$total" -le 9 ];  then echo "2 - Medium"
  elif [ "$total" -le 12 ]; then echo "1 - High"
  else                           echo "0 - Critical"
  fi
}

# Picklist-värdena i Custom.ChangeClassification. Tar både kortform och fullt namn.
classification_value() {
  case "$(echo "$1" | tr '[:upper:]' '[:lower:]')" in
    standard|"standard change")   echo "Standard Change" ;;
    normal|"normal change")       echo "Normal Change" ;;
    emergency|"emergency change") echo "Emergency Change" ;;
    no|none|"no change")          echo "No Change" ;;
    *) echo "Okänd classification: $1 (standard|normal|emergency|no)" >&2; exit 1 ;;
  esac
}

# Parsar story-flaggorna ur "$@" till de globala variablerna nedan.
# Okända flaggor lämnas kvar i REST för anroparen.
parse_story_flags() {
  TITLE= DESC= AC= CLASSIFICATION= IMPACT= LIKELIHOOD= RISKCOMMENT= RN_HEADER= RN_TEXT= RN_OFF=
  REST=()
  while [ $# -gt 0 ]; do
    case "$1" in
      --title) TITLE=$2; shift 2 ;;
      --description) DESC=$2; shift 2 ;;
      --acceptance) AC=$2; shift 2 ;;
      --classification) CLASSIFICATION=$(classification_value "$2"); shift 2 ;;
      --risk-impact) IMPACT=$2; shift 2 ;;
      --risk-likelihood) LIKELIHOOD=$2; shift 2 ;;
      --risk-comment) RISKCOMMENT=$2; shift 2 ;;
      --release-note-header) RN_HEADER=$2; shift 2 ;;
      --release-note-text) RN_TEXT=$2; shift 2 ;;
      --no-release-note) RN_OFF=1; shift ;;
      *) REST+=("$1"); shift ;;
    esac
  done
  if { [ -n "$RN_HEADER" ] && [ -z "$RN_TEXT" ]; } || { [ -z "$RN_HEADER" ] && [ -n "$RN_TEXT" ]; }; then
    echo "Release note kräver både --release-note-header och --release-note-text" >&2
    exit 1
  fi
  if [ -n "$RN_HEADER" ] && [ -n "$RN_OFF" ]; then
    echo "--no-release-note går inte ihop med --release-note-header/--release-note-text" >&2
    exit 1
  fi
  if { [ -n "$IMPACT" ] && [ -z "$LIKELIHOOD" ]; } || { [ -z "$IMPACT" ] && [ -n "$LIKELIHOOD" ]; }; then
    echo "Risk kräver både --risk-impact och --risk-likelihood (risknivån räknas ut från dem)" >&2
    exit 1
  fi
}

# Bygger FIELDS-arrayen (field=value) av det parse_story_flags satte. Tomma flaggor utelämnas.
build_story_fields() {
  FIELDS=()
  [ -n "$DESC" ]           && FIELDS+=("System.Description=$DESC")
  [ -n "$AC" ]             && FIELDS+=("Microsoft.VSTS.Common.AcceptanceCriteria=$AC")
  [ -n "$CLASSIFICATION" ] && FIELDS+=("Custom.ChangeClassification=$CLASSIFICATION")
  [ -n "$RISKCOMMENT" ]    && FIELDS+=("Custom.Riskkommentarer=$RISKCOMMENT")
  if [ -n "$IMPACT" ]; then
    FIELDS+=(
      "Custom.RiskImpact=$IMPACT"
      "Custom.RiskLikelihood=$LIKELIHOOD"
      "Microsoft.VSTS.Common.Risk=$(risk_level "$IMPACT" "$LIKELIHOOD")"
    )
  fi
  if [ -n "$RN_HEADER" ]; then
    FIELDS+=(
      "HRM.ReleaseNote=true"
      "Custom.ReleaseNoteheader=$RN_HEADER"
      "Custom.ReleaseNotetext=$RN_TEXT"
    )
  elif [ -n "$RN_OFF" ]; then
    FIELDS+=("HRM.ReleaseNote=false")
  fi
}

story_url() { echo "$ORG/$PROJECT/_workitems/edit/$1"; }

# De enda pipelines ado-list-runs och ado-run-log släpper igenom.
pipeline_name() {
  case "$1" in
    unit)        echo "UnitTests .NET" ;;
    integration) echo "IntegrationTests .NET" ;;
    prtests)     echo "PrTests" ;;
    artifact)    echo "HRM Create Artifact .net" ;;
    deploy)      echo "HRM-Deploy" ;;
    *) echo "Okänd pipeline: $1 (unit|integration|prtests|artifact|deploy)" >&2; exit 1 ;;
  esac
}
ALLOWED_PIPELINES="UnitTests .NET|IntegrationTests .NET|PrTests|HRM Create Artifact .net|HRM-Deploy"
