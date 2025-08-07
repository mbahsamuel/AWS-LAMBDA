#!/bin/bash

# Exit if any command fails
set -e

# Define variables
LAMBDA_DIR="lambda"
ZIP_NAME="vpc_traffic_monitor.zip"

# Navigate to lambda directory
cd "$LAMBDA_DIR"

# Remove old zip if it exists
if [ -f "$ZIP_NAME" ]; then
  echo "Removing old $ZIP_NAME..."
  rm "$ZIP_NAME"
fi

# Create zip archive
echo "Creating $ZIP_NAME from vpc_traffic_monitor.py..."
zip "$ZIP_NAME" vpc_traffic_monitor.py > /dev/null

# Go back to root directory
cd ..

echo "✅ Build complete: $LAMBDA_DIR/$ZIP_NAME created"
