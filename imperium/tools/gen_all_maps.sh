#!/bin/sh
# Regenerates both map sets, the features, sea zones and the extended province list (needs /tmp/claude-0/ne, ne3 and the cached pickles).
set -e
cd "$(dirname "$0")/.."
python3 tools/gen_map_step1.py
python3 tools/gen_map_step2.py
python3 tools/gen_map_features_classic.py
python3 tools/gen_map600_step1.py
python3 tools/gen_map600_step2.py
python3 tools/gen_sea_zones.py
python3 tools/gen_map600_docs.py
python3 tools/validate_map.py data/map
python3 tools/validate_map.py data/map600
