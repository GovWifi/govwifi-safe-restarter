BUNDLE_FLAGS = --build-arg BUNDLE_INSTALL_CMD='bundle config set without test && bundle install --jobs 20 --retry 5'
TEST_BUNDLE_FLAGS = --build-arg BUNDLE_INSTALL_CMD='bundle install --jobs 20 --retry 5'
DOCKER_FLAGS = -f docker-compose.yml
DOCKER_COMPOSE = docker compose

ifdef DEPLOYMENT
	BUNDLE_FLAGS = --build-arg BUNDLE_INSTALL_CMD='bundle install --without test'
	DOCKER_COMPOSE += -f docker-compose.development.yml
endif

DOCKER_BUILD_CMD = $(DOCKER_COMPOSE) $(DOCKER_FLAGS) build $(BUNDLE_FLAGS)

build:
	$(DOCKER_BUILD_CMD)

test-build:
	$(DOCKER_COMPOSE) $(DOCKER_FLAGS) build $(TEST_BUNDLE_FLAGS)

prebuild:
	$(DOCKER_BUILD_CMD)
	$(DOCKER_COMPOSE) up --no-start

serve: test-build
	$(DOCKER_COMPOSE) up -d

lint: test-build
	$(DOCKER_COMPOSE) run --rm app bundle exec rubocop

test-rspec: serve
	$(DOCKER_COMPOSE) run --rm app rspec

test: test-rspec
	$(MAKE) stop

stop:
	$(DOCKER_COMPOSE) kill
	$(DOCKER_COMPOSE) rm -f

.PHONY: build test-build serve lint test test-rspec stop
