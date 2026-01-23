# imagen-upscaling
bash script to upscale images using google's **imagen-4.0-upscale-preview** upscaling model. 

## Prerequisites

1. Have a Google Cloud account with Vertex AI enabled.
2. Have **google-cloud-sdk** installed and authenticated (`gcloud auth login`).

    If you don't have the SDK installed yet, you can refer to the [gcloud SDK installation guide](https://docs.cloud.google.com/sdk/docs/install-sdk?hl=en)

## How to use it

1. You need to create a bucket in Cloud Storage and to be able to upload and retrieve images. You can create two folders inside your bucket, e.g. `input-images` & `upscaled-images`.

2. Upload the image in the input folder and copy it's gsutil URI. Then copy the gsutil URI of the output folder.

    Your URIs should be something like `gs://BUCKET_NAME/INPUT_FOLDER/IMAGE` and `gs://BUCKET_NAME/OUTPUT_FOLDER`

3. Run the `upscale-request.sh` script with your URIs:
```
./upscale-request.sh --input-uri="YOUR_INPUT_URI" --output-uri="YOUR_OUTPUT_URI" --factor=2
```

## Prompt file

The script automatically reads the prompt from `prompt.txt`. You should personalize the prompt to match your specific image for the best upscaling results and I suggest using an LLM.
- **No Quotes**: Do not wrap your prompt in double quotes.
- **Comments**: Lines starting with # (and blank lines) are ignored.
- **Multi-prompt Management**: You can save multiple prompts in the same file as long as you comment out the ones you aren't using with #.

### Example
This is the prompt I used to upscale a high-contrast circular logo with text:
```
High-resolution vector-style upscale of a circular logo. Maintain perfectly smooth circular borders, crisp white typography, and flat, solid red and green colors. Ensure the edges of the carnation and the small icon at the bottom remain sharp and clean. Absolutely no digital noise or painterly texture.
```

## Options

The script supports the following arguments

| Option | Description | Default |
| :--- | :--- | :--- |
| `--input-uri` | **Required.** The Cloud Storage URI of the source image. | None |
| `--output-uri` | **Required.** The Cloud Storage path where the result will be saved. | None |
| `--project-id` | Your Google Cloud Project ID. | Uses gcloud config to get the current one |
| `--factor` | The scaling factor for the upscale. Supported: `2`, `3`, `4`. | `2` |
| `--zone` | The Google Cloud region to use for the Vertex AI API. | `us-central1` |
| `--watermark` | Whether to add an invisible digital watermark (SynthID). | `true` |

## Important notes

1. **Output Resolution**: The final output resolution of the image after applying the upscale factor must not exceed 17 megapixels.
2. **Debugging**: check the `request.json` to see all the parameters being used.
3. **Regional Availability**: As of January 2026, this model is currently only available in the `us-central1 zone`. 
4. **Documentation**: For more details on parameters and model behavior, refer to the [Vertex AI Image Upscaling Documentation](https://docs.cloud.google.com/vertex-ai/generative-ai/docs/image/upscale-image?hl=en).
