#!/bin/bash
lsof -i TCP -s TCP:ESTABLISHED
# for getting full detailed we can also use following command
# sudo lsof -i TCP -s TCP:ESTABLISHED
