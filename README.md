````markdown
# README – Morse Decoder in VHDL (FPGA / Basys-3)

## Overview

This project implements a Morse decoder in VHDL for the Basys-3 FPGA board. It is based on the lecture “Overview of VHDL Using an Example (Morse Decoder)” at Hochschule Bremen.

The circuit detects short and long Morse pulses, decodes them into letters from A to Z and digits from 0 to 9, and displays the recognized character on the 7-segment display of the Basys-3 board.

## Features

- Detection of short and long Morse pulses
- Detection of pauses and character endings
- Decoding of Morse sequences using a shift register
- Output of recognized characters on the 7-segment display
- Visualization of pulse duration using 16 LEDs
- Reset function

## Hardware

- FPGA board: Digilent Basys-3 (Artix-7)
- Inputs:
  - Morse button
  - Reset button
- Outputs:
  - 7-segment display
  - 16 LEDs for pulse visualization

The LED row is used as an input aid. Half of the LED row represents a short pulse, while the full LED row represents a long pulse.

## System Architecture

```text
clk ──► step_generator ──► pulse_detection ──► character_detection ──► 7-segment_driver
                    │                     │                         │
                 reset                pulseType              asciiCharacter
````

The architecture consists of several separate VHDL modules. The step generator provides the time base. The pulse detection module classifies the input as a short or long pulse. The character detection module decodes the Morse sequence. The 7-segment driver handles the display output.

## 1. Step Generator

The step generator derives a slower step clock from the 100 MHz FPGA clock. This step clock serves as the time base for Morse recognition.

Typical classification:

* short pulse: 1 to 3 steps
* long pulse: 5 to 9 steps
* character pause: from 10 steps

## 2. pulstypen.vhd

The file `pulstypen.vhd` defines the enumeration type `pulsArt_t`.

Possible values:

```vhdl
kurz
lang
pause
kein
```

This data type is passed between the modules and describes the detected pulse type.

## 3. pulserkennung.vhd

The module `pulserkennung.vhd` measures the duration of a button press using the step clock.

Process:

* Button pressed: counter runs
* Button released: duration is evaluated
* Duration is classified as short or long pulse
* Pauses are also detected

The module is implemented as a finite state machine.

## 4. buchstabenerkennung.vhd

The module `buchstabenerkennung.vhd` stores the detected pulse types in a shift register. After a pause, the Morse sequence is evaluated and assigned to a character.

Examples:

```text
U = short short long
3 = short short short long long
```

Invalid sequences are displayed as an error character.

## 5. siebensegmenttreiber.vhd

The module `siebensegmenttreiber.vhd` converts the recognized character into a bit pattern for the 7-segment display.

Notes:

* The display is low-active.
* Unsupported or invalid characters are displayed as a minus sign.

## 6. Pin Assignment

The file `Basys3_Master-hsb.xdc` contains the pin assignment for the Basys-3 board.

It connects, among others:

* clock
* buttons
* LEDs
* 7-segment display

to the physical FPGA pins.

## Simulation

Testbenches can be used for the main modules.

Recommended testbenches:

```text
pulserkennung_Tb.vhd
buchstabenerkennung_Tb.vhd
```

The simulation verifies the correct detection of short pulses, long pulses, pauses, and complete Morse characters.

## Build & Deployment

1. Open the project in Vivado.
2. Add the VHDL files and constraints.
3. Run synthesis.
4. Run implementation.
5. Generate the bitstream.
6. Connect the Basys-3 board.
7. Program the FPGA through the Hardware Manager.

## Recommended Folder Structure

```text
/src
   pulstypen.vhd
   pulserkennung.vhd
   buchstabenerkennung.vhd
   siebensegmenttreiber.vhd
   morsedekoder.vhd

/sim
   pulserkennung_Tb.vhd
   buchstabenerkennung_Tb.vhd

/constraints
   Basys3_Master-hsb.xdc

README.md
```

## License

This project is based on teaching material from Hochschule Bremen. Custom VHDL code may be published under a suitable open-source license, for example the MIT License.

```
```


````markdown
# README – Morse-Dekoder in VHDL (FPGA / Basys-3)

## Überblick

Dieses Projekt implementiert einen Morse-Dekoder in VHDL für das FPGA-Board Basys-3. Grundlage ist die Vorlesung „Überblick über VHDL anhand eines Beispiels (Morse-Dekoder)“ der Hochschule Bremen.

Die Schaltung erkennt kurze und lange Morse-Impulse, dekodiert daraus Buchstaben von A bis Z sowie Ziffern von 0 bis 9 und gibt das erkannte Zeichen auf der 7-Segment-Anzeige des Basys-3-Boards aus.

## Funktionen

- Erkennung kurzer und langer Morse-Impulse
- Erkennung von Pausen und Zeichenenden
- Dekodierung von Morse-Sequenzen über ein Schieberegister
- Ausgabe erkannter Zeichen auf der 7-Segment-Anzeige
- Visualisierung der Impulsdauer über 16 LEDs
- Reset-Funktion

## Hardware

- FPGA-Board: Digilent Basys-3 (Artix-7)
- Eingaben:
  - Morse-Taster
  - Reset-Taster
- Ausgaben:
  - 7-Segment-Anzeige
  - 16 LEDs zur Impulsvisualisierung

Die LED-Reihe dient als Hilfe bei der Eingabe. Eine halbe LED-Reihe entspricht einem kurzen Impuls, eine ganze LED-Reihe einem langen Impuls.

## Systemarchitektur

```text
clk ──► schrittgenerator ──► pulserkennung ──► buchstabenerkennung ──► 7-Segment-Treiber
                    │                     │                       │
                 reset                 pulsArt                asciiBuchstabe
````

Die Architektur besteht aus mehreren getrennten VHDL-Modulen. Der Schrittgenerator erzeugt die Zeitbasis. Die Pulserkennung klassifiziert die Eingabe als kurzer oder langer Impuls. Die Buchstabenerkennung dekodiert die Morse-Sequenz. Der 7-Segment-Treiber übernimmt die Anzeige.

## 1. Schrittgenerator

Der Schrittgenerator erzeugt aus dem FPGA-Takt von 100 MHz einen langsameren Schritttakt. Dieser Schritttakt bildet die Zeitbasis für die Morse-Erkennung.

Typische Einteilung:

* kurzer Impuls: 1 bis 3 Schritte
* langer Impuls: 5 bis 9 Schritte
* Zeichenpause: ab 10 Schritten

## 2. pulstypen.vhd

Die Datei `pulstypen.vhd` definiert den Aufzählungstyp `pulsArt_t`.

Mögliche Werte:

```vhdl
kurz
lang
pause
kein
```

Dieser Datentyp wird zwischen den Modulen weitergegeben und beschreibt die erkannte Pulsart.

## 3. pulserkennung.vhd

Das Modul `pulserkennung.vhd` misst die Dauer eines Tastendrucks anhand des Schritttakts.

Ablauf:

* Taster gedrückt: Zähler läuft
* Taster losgelassen: Dauer wird ausgewertet
* Dauer wird als kurzer oder langer Impuls klassifiziert
* Pausen werden ebenfalls erkannt

Das Modul arbeitet mit einem endlichen Automaten.

## 4. buchstabenerkennung.vhd

Das Modul `buchstabenerkennung.vhd` sammelt die erkannten Pulsarten in einem Schieberegister. Nach einer Pause wird die Morse-Sequenz ausgewertet und einem Zeichen zugeordnet.

Beispiele:

```text
U = kurz kurz lang
3 = kurz kurz kurz lang lang
```

Bei ungültigen Sequenzen wird ein Fehlerzeichen ausgegeben.

## 5. siebensegmenttreiber.vhd

Das Modul `siebensegmenttreiber.vhd` wandelt das erkannte Zeichen in ein Bitmuster für die 7-Segment-Anzeige um.

Hinweise:

* Die Anzeige ist low-aktiv.
* Nicht darstellbare oder ungültige Zeichen werden als Minus dargestellt.

## 6. Pin-Zuordnung

Die Datei `Basys3_Master-hsb.xdc` enthält die Pin-Zuordnung für das Basys-3-Board.

Sie verbindet unter anderem:

* Takt
* Taster
* LEDs
* 7-Segment-Anzeige

mit den physischen FPGA-Pins.

## Simulation

Für die wichtigsten Module können Testbenches verwendet werden.

Empfohlene Testbenches:

```text
pulserkennung_Tb.vhd
buchstabenerkennung_Tb.vhd
```

Die Simulation prüft die korrekte Erkennung von kurzen Impulsen, langen Impulsen, Pausen und vollständigen Morse-Zeichen.

## Build & Deployment

1. Projekt in Vivado öffnen.
2. VHDL-Dateien und Constraints hinzufügen.
3. Synthese starten.
4. Implementierung ausführen.
5. Bitstream erzeugen.
6. Basys-3-Board verbinden.
7. Bitstream über den Hardware Manager auf das FPGA laden.

## Empfohlene Ordnerstruktur

```text
/src
   pulstypen.vhd
   pulserkennung.vhd
   buchstabenerkennung.vhd
   siebensegmenttreiber.vhd
   morsedekoder.vhd

/sim
   pulserkennung_Tb.vhd
   buchstabenerkennung_Tb.vhd

/constraints
   Basys3_Master-hsb.xdc

README.md
```

## Lizenz

Dieses Projekt basiert auf Lehrmaterial der Hochschule Bremen. Eigener VHDL-Code kann unter einer passenden Open-Source-Lizenz, z. B. MIT, veröffentlicht werden.

```
```
