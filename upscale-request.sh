#!/bin/bash

#Set default values
ZONE="us-central1"
FACTOR="2"
PROJECT_ID=$(gcloud config get-value project 2>/dev/null)
PROMPT_FILE="prompt.txt"
WATERMARK="true"

#Parse Arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    --zone=*) ZONE="${1#*=}"; shift ;;
    --project-id=*) PROJECT_ID="${1#*=}"; shift ;;
    --input-uri=*) INPUT_URI="${1#*=}"; shift ;;
    --output-uri=*) OUTPUT_URI="${1#*=}"; shift ;;
    --factor=*) FACTOR="${1#*=}"; shift ;;
    --watermark=*) WATERMARK="${1#*=}"; shift ;;
    *) echo "Invalid option: $1"; exit 1 ;;
  esac
done

#Validation
if [[ -z "$PROJECT_ID" || -z "$INPUT_URI" || -z "$OUTPUT_URI" ]]; then
  echo "Usage: $0 --input-uri=GS_PATH --output-uri=GS_PATH [--zone=ZONE] [--factor=FACTOR] [--project-id=ID]"
  exit 1
fi

#Extract prompt from file (ignoring comment lines starting with #)
PROMPT=$(grep -v -e '^#' -e '^$' "$PROMPT_FILE")

#Generate JSON
cat << EOF > request.json
{
  "instances": [
    {
      "prompt": "$PROMPT",
      "image": {
        "gcsUri": "$INPUT_URI"
      }
    }
  ],
  "parameters": {
    "mode": "upscale",
    "addWatermark": $WATERMARK,
    "storageUri": "$OUTPUT_URI",
    "outputOptions": {
      "mimeType": "image/png"
    },
    "upscaleConfig": {
      "upscaleFactor": "x$FACTOR"
    }
  }
}
EOF

#Execute Request
curl -X POST \
     -H "Authorization: Bearer $(gcloud auth print-access-token)" \
     -H "Content-Type: application/json; charset=utf-8" \
     -d @request.json \
     "https://${ZONE}-aiplatform.googleapis.com/v1/projects/${PROJECT_ID}/locations/${ZONE}/publishers/google/models/imagen-4.0-upscale-preview:predict"