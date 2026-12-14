import ..protocol as protocol

// Auto generated class for protocol message
class CPU2Sleep extends protocol.Data:

  static MT := 47
  static MT_NAME := "CPU2Sleep"

  static WAKE-ON-EVENT := 2
  static WAKE-MESSAGE-TYPES := 3
  static WIFI-OVERRIDE-MODE := 10
  static WIFI-OVERRIDE-MODE_FORCE-OFF := 0
  static WIFI-OVERRIDE-MODE_FORCE-ON := 1
  static WIFI-OVERRIDE-MODE_CLEAR-OVERRIDE := 2

  static WIFI-OVERRIDE-MODE_STRINGS := {
    0: "Force Off",
    1: "Force On",
    2: "Clear Override",
  }

  static wifi-override-mode-from-int value/int -> string:
    return WIFI-OVERRIDE-MODE_STRINGS.get value --if-absent=(: "unknown")

  static SLEEP-TRANSITION := 11
  static SLEEP-TRANSITION_AWAKE := 0
  static SLEEP-TRANSITION_PREPARE-DEEP-SLEEP := 1

  static SLEEP-TRANSITION_STRINGS := {
    0: "Awake",
    1: "Prepare Deep Sleep",
  }

  static sleep-transition-from-int value/int -> string:
    return SLEEP-TRANSITION_STRINGS.get value --if-absent=(: "unknown")

  static WAKE-MECHANISM := 12
  static WAKE-MECHANISM_SCL-PULSE := 0
  static WAKE-MECHANISM_LP-I2C-POLL := 1
  static WAKE-MECHANISM_RESERVED := 2

  static WAKE-MECHANISM_STRINGS := {
    0: "SCL Pulse",
    1: "LP I2C Poll",
    2: "Reserved",
  }

  static wake-mechanism-from-int value/int -> string:
    return WAKE-MECHANISM_STRINGS.get value --if-absent=(: "unknown")


  constructor:
    super

  constructor.from-data data/protocol.Data:
    super.from-data data

  /**
   * Creates a protocol.Data object with all available fields for this message type.
   *
   * This is a comprehensive helper that accepts all possible fields.
   * For method-specific usage, consider using the dedicated request/response methods.
   *
   * Returns: A protocol.Data object with the specified field values
   */
  static data --wake-on-event/bool?=null --wake-message-types/List?=null --wifi-override-mode/int?=null --sleep-transition/int?=null --wake-mechanism/int?=null --base-data/protocol.Data?=protocol.Data -> protocol.Data:
    data := base-data
    if wake-on-event != null: data.add-data-bool WAKE-ON-EVENT wake-on-event
    if wake-message-types != null: data.add-data-list-uint16 WAKE-MESSAGE-TYPES wake-message-types
    if wifi-override-mode != null: data.add-data-uint WIFI-OVERRIDE-MODE wifi-override-mode
    if sleep-transition != null: data.add-data-uint SLEEP-TRANSITION sleep-transition
    if wake-mechanism != null: data.add-data-uint WAKE-MECHANISM wake-mechanism
    return data

  /**
   * Creates a GET Request message for CPU2 Sleep.
   *
   * Returns: A Message ready to be sent
   */
  static get-msg --base-data/protocol.Data?=protocol.Data -> protocol.Message:
    return protocol.Message.with-method MT protocol.Header.METHOD-GET base-data

  /**
   * Creates a SET Request message for CPU2 Sleep.
   *
   * Returns: A Message ready to be sent
   */
  static set-msg --base-data/protocol.Data?=protocol.Data -> protocol.Message:
    return protocol.Message.with-method MT protocol.Header.METHOD-SET base-data

  /**
   * Should CPU1 wake up CPU2 on new events / messages
   */
  wake-on-event -> bool:
    return get-data-bool WAKE-ON-EVENT

  /**
   * For an ESP-link Prepare Deep Sleep request, select Button (38), Power Info (48),
   * or both. Button wake requires a default-ID Button subscription with RAM storage
   * and no timeout or duration; the press must be released before requesting sleep.
   * Power Info selects an external-power connection edge and needs no subscription.
   * At least one supported message type is required.
   */
  wake-message-types -> List:
    return get-data-list-uint16 WAKE-MESSAGE-TYPES

  /**
   * Forced WiFi override mode.
   *
   * Valid values:
   * - WIFI-OVERRIDE-MODE_FORCE-OFF (0): Force WiFi off for the Duration timeout (or indefinitely if Duration is omitted).
   * - WIFI-OVERRIDE-MODE_FORCE-ON (1): Force WiFi on for the Duration timeout (or indefinitely if Duration is omitted).
   * - WIFI-OVERRIDE-MODE_CLEAR-OVERRIDE (2): Clear any forced WiFi override and return to normal WiFi power behavior.
   */
  wifi-override-mode -> int:
    return get-data-uint WIFI-OVERRIDE-MODE

  /**
   * Selects the ESP-link deep-sleep handshake for SET. Awake (0) indicates CPU2's
   * inbound reader is ready and permits retained events to be delivered. Prepare
   * Deep Sleep (1) requests retention and wake with fields 3 and 12. CPU1 can reject
   * preparation when busy, charging or externally powered. A missing reply does not
   * confirm that retention or wake was accepted.
   *
   *
   * Valid values:
   * - SLEEP-TRANSITION_AWAKE (0): Awake
   * - SLEEP-TRANSITION_PREPARE-DEEP-SLEEP (1): Prepare Deep Sleep
   */
  sleep-transition -> int:
    return get-data-uint SLEEP-TRANSITION

  /**
   * Wake mechanism requested with Prepare Deep Sleep. Current firmware accepts only
   * SCL Pulse (0); support depends on board configuration and requires electrical
   * validation. Values 1 and 2 are reserved and not supported.
   *
   *
   * Valid values:
   * - WAKE-MECHANISM_SCL-PULSE (0): SCL Pulse
   * - WAKE-MECHANISM_LP-I2C-POLL (1): Reserved for future use; not supported.
   * - WAKE-MECHANISM_RESERVED (2): Not supported.
   */
  wake-mechanism -> int:
    return get-data-uint WAKE-MECHANISM

  stringify -> string:
    return {
      "wakeOnEvent": wake-on-event,
      "wakeMessageTypes": wake-message-types,
      "wifiOnOff": wifi-override-mode,
      "sleepTransition": sleep-transition,
      "wakeMechanism": wake-mechanism,
    }.stringify
