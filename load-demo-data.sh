#!/bin/bash
# ================================================================
# RAKTHORA – Load Demo Data
# Compiles DemoDataLoader and inserts fictional demo records into
# the bloodbank database. Safe to run multiple times (idempotent).
# ================================================================

set -e

echo "[RAKTHORA] Checking JDK..."
java -version 2>/dev/null || { echo "ERROR: Java not found. Install JDK 17+."; exit 1; }

# Resolve connector jar
CONNECTOR=$(ls lib/*.jar 2>/dev/null | head -1)
if [ -z "$CONNECTOR" ]; then
  echo "ERROR: No jar found in lib/"
  echo "Download mysql-connector-j-x.x.x.jar and place it in lib/"
  exit 1
fi
echo "[RAKTHORA] Using connector: $CONNECTOR"

# Compile DemoDataLoader (reuses compiled main classes in out/)
echo "[RAKTHORA] Compiling DemoDataLoader..."
mkdir -p out

javac -cp "$CONNECTOR:out" -d out src/tools/DemoDataLoader.java

echo "[RAKTHORA] Compilation successful."

# Run
echo "[RAKTHORA] Loading demo data..."
echo ""
java -cp "out:$CONNECTOR" tools.DemoDataLoader
