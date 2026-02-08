# VHDL-clock-calendar-for-nexys-4DDR
Full clock and calendar system with extra features implemented on the Digilent Nexys 4 DDR FPGA development board.

# FPGA Clock and Calendar – Nexys 4 DDR

## Overview
This project implements a full digital clock and calendar system with extended functionality on the **Digilent Nexys 4 DDR FPGA development board**.

The system includes multiple operating modes such as real-time clock, timer, stopwatch, and date management, with user interaction through board switches and push buttons.

The clock also displays the current weekday on a VGA-connected display (valid for Gregorian calendar dates).

---

## Features
- Real-time clock (HH:MM:SS:CC)
- Date display (DD/MM/YYYY)
- Time configuration mode
- Date configuration mode
- Countdown timer
- Stopwatch
- Leap year support
- Date support from year 1582 to 9999
- VGA weekday display

---

## Hardware Platform
- Digilent Nexys 4 DDR FPGA Board
- VGA output for weekday display
- On-board switches and push buttons for control

---

## Programming the Board
Programming the board is very simple:

1. Generate the bitstream in Vivado
2. Connect the Nexys 4 DDR via USB
3. Open Hardware Manager
4. Program the device
5. Load the generated `.bit` file

Once programmed, the system starts automatically when powered ON.

---

## Basic Controls

### Power and Reset
- **SW0** → System ON/OFF  
- **SW15** → Global Reset (resets all clock parameters)

The clock resumes from the last stored time when powered ON again.

---

## Operating Modes

The system has **6 operating modes**, selected using switches:

**Mode selection → SW1, SW2, SW3**

| Switch Code | Mode |
|---|---|
| 000 or 111 | Normal Clock |
| 001 | Time Configuration |
| 010 | Countdown Timer |
| 011 | Stopwatch |
| 100 | Date Display |
| 110 | Date Configuration |

---

## Mode Description

### Normal Clock
Displays:
- Hours
- Minutes
- Seconds
- Centiseconds

The clock keeps counting even if another mode is selected (as long as power is ON).

---

### Time Configuration Mode
Push buttons control adjustment:

| Button | Function |
|---|---|
| BTNU | Increase value |
| BTND | Decrease value |
| BTNL | Previous field |
| BTNR | Next field |
| BTNC | Enter / Confirm |

Configuration order:
- Centiseconds → Seconds → Minutes → Hours

Press **SET** to start adjustment and again to confirm values. 

---

### Countdown Timer
- Configure start time using buttons
- Press SET to start countdown
- Press SET again to stop
- Timer resets to zero after stop
---

### Stopwatch
- SET → Start
- SET → Stop
- SET → Resume
- DOWN → Reset to zero
---

### Date Display
Displays:
- Day
- Month
- Year
---

### Date Configuration
Similar to time configuration.

Special behavior:
- Year digits configured individually
- Supports leap years automatically

Supported date range:
- Year 1 → Year 9999
---

## System Notes
- Weekday display is only valid for Gregorian calendar dates (post 1582).
- System state persists between power cycles (time is restored after reboot).
---

## Technologies Used
- FPGA Design
- VHDL
- Vivado Design Suite
- Digital System Design

---

## Possible Future Improvements
- Alarm functionality
- External RTC synchronization
- UART / USB time sync
- UI improvements
---

## Author
Job Tomé
