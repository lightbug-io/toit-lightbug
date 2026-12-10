import gpio
import i2c
import spi
import system
import lightbug.devices.i2c-device show I2C
import .base as base

main:
  if system.architecture != "esp32s31": throw "RTKZERO peripheral test requires an ESP32-S31"

  sensors-ok := check-sensors
  flash-ok := check-flash
  print "RTKZERO peripheral check $(sensors-ok and flash-ok ? "PASS" : "FAIL")"
  base.run

check-sensors -> bool:
  ok := false
  error := catch:
    // Use the internal P1 bus before base.run takes ownership of it.
    bus := i2c.Bus --sda=I2C.I2C-SDA --scl=I2C.I2C-SCL --pull-up=true
    try:
      // SA0 is pulled high on RTKZERO. Also check the alternate strap address.
      // The original LSM6DS3TR and the TR-C have different IDs.
      imu-ok := check-i2c-id bus "LSM6DS3TR" [0x6b, 0x6a] 0x0f [0x69, 0x6a]
      mag-ok := check-i2c-id bus "LIS2MDL" [0x1e] 0x4f [0x40]
      ok = imu-ok and mag-ok
    finally:
      bus.close
  if error:
    print "RTKZERO sensor I2C FAIL: $error"
    return false
  return ok

check-i2c-id bus/i2c.Bus name/string addresses/List register/int expected/List -> bool:
  observed := []
  addresses.do: | address |
    location := "0x$(%02x address)"
    id := 0
    error := catch:
      device := bus.device address
      try:
        id = (device.read-reg register 1)[0]
      finally:
        device.close
    if error:
      observed.add "$location $error"
    else:
      value := "0x$(%02x id)"
      if expected.contains id:
        print "RTKZERO $name PASS: I2C $location, WHO_AM_I $value"
        return true
      observed.add "$location WHO_AM_I $value"
  print "RTKZERO $name FAIL: $(observed.join ", ")"
  return false

check-flash -> bool:
  id /ByteArray? := null
  error := catch: id = read-flash-id
  if error:
    print "RTKZERO W25Q80DV FAIL: $error"
    return false
  ok := id == #[0xef, 0x40, 0x14]
  print "RTKZERO W25Q80DV $(ok ? "PASS" : "FAIL"): JEDEC $id"
  return ok

read-flash-id -> ByteArray:
  // Keep HOLD# and WP# deasserted during the standard SPI transaction.
  hold := gpio.Pin 9 --output=true --value=1
  try:
    wp := gpio.Pin 14 --output=true --value=1
    try:
      bus := spi.Bus --mosi=11 --miso=13 --clock=12
      try:
        flash := bus.device --cs=10 --frequency=1_000_000
        bytes := #[0x9f, 0, 0, 0] // Read JEDEC ID under one assertion of CS#.
        flash.transfer bytes --read=true
        return bytes[1..]
      finally:
        bus.close
    finally:
      wp.close
  finally:
    hold.close
