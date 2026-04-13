# Weather Forecast App

A Ruby on Rails application that retrieves and displays the weather forecast based on a user-provided address.

## Features
 - Accepts a user-provided address, autocomplete added for nice to have
 - Retrieves 5 day forecast in Farenheit and Celsius
 - Caches forecast data using Rails.cache by Zip code for 30 mins
 - Indicates whether the results are using Cached or Live Data
 - Restricted to US Addresses only

 ## Architecture Overview

 Uses a Service-Oriented Architecture with separation of concerns:

 ### Domain Layer (Plain Old Ruby Objects)

- `Weather`
  - Contains the data for a given Zipcode
  - Contains the current weather and the forecast data

- `Forecast`
  - A single day forecast
  - Includes the high/low temperatures in both Farenheit and Celsius

- `WeatherApiResponse`
  - Data model representing the external API response
  - Assist with keeping the external data separate from Domain Models.


### Service Layer

- `WeatherService`
  - Retrieves and transforms weather data from the external API
  - Converts raw API responses into domain Objects (`Weather`, `Forecast`)

- `AddressService`
  - Resolves and normalizes the address

## Enviroment Variables
These are only hardcoded as this is a throw-away application. Put these in your local `.env` file

WEATHER_API_KEY=d59f1bee8ad8407d812110610261304
GEOAPIFY_API_KEY=daceb28df1964c579318be1b73d4244e
GEOPAPIFY_AUTOCOMPLETE_URL=https://api.geoapify.com/v1/geocode/autocomplete

## Local Setup
```bash
bundle install
rails dev:cache
bundle exec rspec
rails server
