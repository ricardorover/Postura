#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p .build
swiftc -swift-version 6 -parse-as-library -module-cache-path "${SWIFT_MODULE_CACHE:-.build/modules}" Sources/Monitoring/{Scoring,Suspension,Validation}.swift Tests/*.swift -o .build/tests
.build/tests
