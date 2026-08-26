#!/bin/sh
set -e
APP_MODE=development bundle exec rake db:migrate
APP_MODE=development bundle exec ruby app.rb -p $PORT -o 0.0.0.0
