#!/usr/bin/env bash
# Build script for deploying OpenBoard on Render.com
set -o errexit

bundle install
bundle exec rails assets:precompile
bundle exec rails assets:clean
bundle exec rails db:migrate

# Seed demo data only on the first deploy (when the database is empty).
bundle exec rails runner "Rails.application.load_seed if Organization.count.zero?"
