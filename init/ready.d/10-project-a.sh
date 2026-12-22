#!/bin/bash
set -e

source /etc/localstack/init/ready.d/lib/public-bucket.bash

create_public_bucket "project-a-bucket" /etc/localstack/init/ready.d/policies/project-a-bucket.json
