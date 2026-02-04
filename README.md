# Weather Forecast

Rails 8 app that shows weather forecasts for US locations.

## Setup

```bash
make build
make up
make ssh
bin/rails db:setup
```

## API Keys

You have two options:

### Option 1: Ask for the master.key

Ask the repo owner for `config/master.key` and place it in the config folder. The credentials are already configured. I sent it in email body.

### Option 2: Create your own keys

Generate new credentials:

```bash
rm config/credentials.yml.enc
EDITOR="nano --wait" bin/rails credentials:edit
```

Add:

```yaml
weather:
  openweathermap_api_key: hello_world_key
  weatherapi_api_key: ola_mundo_key
```

Get your own API keys from:
- https://openweathermap.org/api
- https://www.weatherapi.com

## Features

- Enter zip code or address (US only)
- 30-minute caching per zip code
- Shows fresh vs cached data
- 5-day forecast
- Provider fallback if one fails

## Tests

```bash
make ssh
bundle exec rspec
```
