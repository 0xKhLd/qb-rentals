# qb-rentals

Vehicle rentals for QBCore. Talk to the rental guy, pick a car, pay the price plus a deposit. Bring it back in one piece and you get the deposit back.

## Features

- Multiple rental spots with peds and blips
- Price + deposit, takes cash first then bank
- One rental per player
- Deposit is lost if the car comes back damaged
- Rental car gets deleted if the player leaves
- Keys and fuel handled on spawn

## Requirements

- qb-core
- qb-target
- qb-menu
- LegacyFuel (or change `Config.Fuel`)

## Install

1. Put `qb-rentals` in your resources
2. Add `ensure qb-rentals` after qb-core in server.cfg
3. Edit vehicles and locations in `config.lua`
