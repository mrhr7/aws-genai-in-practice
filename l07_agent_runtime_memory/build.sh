#!/bin/sh
# Package the agent for AgentCore Runtime: our code plus its libraries, built for Linux on ARM64
# (the runtime's processor) and Python 3.13, in one zip file that Terraform uploads to S3.
set -e
rm -rf /tmp/package && mkdir -p build
python -m pip install --quiet --no-warn-conflicts --no-compile --target /tmp/package \
  --platform manylinux2014_aarch64 --python-version 3.13 --only-binary=:all: -r agent/requirements.txt
cp agent/*.py /tmp/package/
python -c "import shutil; shutil.make_archive('build/agent', 'zip', '/tmp/package')"
ls -lh build/agent.zip
