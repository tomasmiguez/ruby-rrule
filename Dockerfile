FROM ruby:3.3-slim
ENV LANG=C.UTF-8

# Default to staging
ARG ENV=staging

# create user
RUN useradd -m fudo --uid 1001

# create dir
WORKDIR /home/fudo/ruby-rrule/

# install required ruby gems
COPY Gemfile rrule.gemspec ./
COPY lib/rrule/version.rb lib/rrule/version.rb
RUN apt update \
 && apt install --no-install-recommends -y build-essential libpq-dev git \
 && bundle install --jobs 8 --retry 3 \
 && apt purge -y --auto-remove build-essential libpq-dev git \
 && apt clean \
 && rm -rf /var/lib/apt/lists/ \
 && rm -rf /usr/local/bundle/cache/

# copy sources
COPY . .

# run
USER fudo
