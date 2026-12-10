import gpio
import .base as base

EXTRA-GPIOS ::= [0, 1, 2, 3, 5, 18, 19, 20, 21, 22, 23]

// Retain ownership so these pins stay inputs while the base application runs.
reserved-gpios_ /List := []

main:
  EXTRA-GPIOS.do: |number/int|
    reserved-gpios_.add (gpio.Pin.in number)
  base.run
