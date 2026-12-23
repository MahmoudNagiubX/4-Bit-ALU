# Build log

What happened while wiring the breadboards in April and May 2026, from the build notes and photos.

<p align="center">
  <img src="images/build-april.webp" alt="Four breadboards from above with logic chips, red switches, LEDs and one display" width="80%" />
</p>

*30 April 2026: switches, arithmetic and logic in place, with the first display.*

## Faults and fixes

| What went wrong | Cause | Fix |
| :--- | :--- | :--- |
| Display stuck on 8 | The decoder's lamp-test pin wasn't connected | Tied pin 3 to 5 V |
| 1 shown as 8 | Lowest and highest decoder inputs swapped | Checked pins 7 and 6 |
| Flickering digits | Weak power between boards and unused inputs left open | Joined the power rails and grounded unused inputs |
| Regulator very hot | A chip fitted backwards, shorting power | Checked the notch on every chip |

## Choices made

- **74HC chips only.** Older 74LS parts pull open inputs up, which fought the 10 kΩ pull-down resistors.
- **CD4511 instead of 74HC47.** It goes blank for numbers it can't show, instead of drawing odd symbols.
- **10 kΩ pull-downs on every switch.** An open CMOS input picks up noise and changes by itself.
- **220 Ω or 330 Ω per segment,** to limit the display current.
