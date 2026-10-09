
from pathlib import Path
from urllib.parse import urljoin
import re
import time
import requests

# Remote dataset directory
base_url = (
    "https://physionet.org/files/hd-semg/1.0.0/"
    "pr_dataset/subject01_session1/"
)

# Local destination
project_dir = Path(__file__).resolve().parent.parent
save_dir = project_dir / "data" / "dynamic_preprocess_subject01_session1"
save_dir.mkdir(parents=True, exist_ok=True)

# Request directory listing
response = requests.get(base_url, timeout=30)
response.raise_for_status()

filenames = sorted(set(re.findall(
    r'dynamic_preprocess_sample\d+\.(?:dat|hea)',
    response.text
)))

print(f"Found {len(filenames)} files")

# Download each file
for filename in filenames:
    url = urljoin(base_url, filename)
    destination = save_dir / filename
    temporary = save_dir / (filename + ".part")

    if destination.exists():
        print(f"Skipping {filename}")
        continue

    for attempt in range(5):
        try:
            downloaded = temporary.stat().st_size if temporary.exists() else 0

            headers = {}
            if downloaded:
                headers["Range"] = f"bytes={downloaded}-"

            with requests.get(
                url, headers=headers, stream=True, timeout=(30, 120)
            ) as download:

                download.raise_for_status()

                if downloaded and download.status_code == 206:
                    content_range = download.headers.get("Content-Range", "")
                    if not content_range.startswith(f"bytes {downloaded}-"):
                        raise RuntimeError("Unexpected resume offset")
                    mode = "ab"

                elif download.status_code == 200:
                    # Server sent the full file, so restart it
                    downloaded = 0
                    mode = "wb"

                else:
                    raise RuntimeError("Unexpected download response")

                remaining = download.headers.get("Content-Length")
                expected_size = (
                    downloaded + int(remaining)
                    if remaining is not None else None
                )

                print(f"Downloading {filename}")

                with open(temporary, mode) as file:
                    for chunk in download.iter_content(chunk_size=1024 * 1024):
                        if chunk:
                            file.write(chunk)

                if expected_size is None:
                    raise RuntimeError("Cannot verify download size")

                if temporary.stat().st_size != expected_size:
                    raise RuntimeError("Incomplete download")

            temporary.replace(destination)
            break

        except (requests.RequestException, OSError) as error:
            print(f"Attempt {attempt + 1} failed: {error}")

            if attempt == 4:
                print(f"Could not finish {filename}")
                break

            time.sleep(3)

print("Download attempts finished!")

