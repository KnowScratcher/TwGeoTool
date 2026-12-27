import json
from pathlib import Path
import requests


def download_json(url: str, output_path: str, timeout: int = 15) -> None:
  response = requests.get(
      url,
      headers={"Accept": "application/json"},
      timeout=timeout,
  )
  response.raise_for_status()

  # Parse as JSON to confirm valid JSON before writing
  data = response.json()

  target = Path(output_path)
  target.parent.mkdir(parents=True, exist_ok=True)

  with target.open("w", encoding="utf-8") as file:
    json.dump(data, file, ensure_ascii=False)


if __name__ == "__main__":
  API_URL = "https://www.geologycloud.tw/api/v1/zh-tw/RockMassStrength?t=.json&all=true"
  OUTPUT_FILE = "strength.geojson"
  download_json(API_URL, OUTPUT_FILE)
  print(f"Saved JSON to {OUTPUT_FILE}")