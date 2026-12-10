import lightbug.messages show Alarm
import lightbug.protocol show Message
import lightbug.services.httpmsg.msgs show create-alarm-data

main:
  alarm := Alarm.set-msg --base-data=(create-alarm-data 3 4 1)
  parsed := Message.from-bytes alarm.bytes-for-protocol
  if (parsed.data.get-data Alarm.DURATION) != #[3]:
    throw "A three-second alarm must send one duration byte"
  if (parsed.data.get-data-uint8 Alarm.BUZZER-PATTERN) != 4:
    throw "The alarm must preserve its buzzer pattern"

  cancel := Alarm.set-msg --base-data=(create-alarm-data 0)
  parsed = Message.from-bytes cancel.bytes-for-protocol
  if (parsed.data.get-data Alarm.DURATION) != #[0]:
    throw "An alarm cancellation must send one zero duration byte"
