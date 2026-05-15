-- morsedekoder.vhd:
-- Ein vereinfachter Morse-Dekoder, als Ueberblick ueber VHDL.
-- Dies ist die Struktur, die die Teil-Komponenten enthaelt.
-- 
-- Da die Komponenten dieser Struktur ueber Signale mit VHDL-Datentypen
-- kommunizieren, die ueber den Datentyp std_logic[_vector] hinausgehen,
-- kann diese Struktur nicht als ein grafisches Xilinx-Block-Diagramm
-- ausgedrueckt werden, sondern muss als Text in VHDL formuliert werden.

library IEEE;
-- Einbinden der Deklaration des Standard-Datentyps std_logic:
use IEEE.STD_LOGIC_1164.ALL;
-- Einbinden der Deklarationen moduluebergreifender Datentypen zur Art
-- der Morse-Pulse:
use work.pulstypen.all;

entity morsedekoder is
  port (
    -- Der Systemtakt von 50 MHz (steigende Flanke zaehlt):
    clk_i: in std_logic;
    -- Freigabeeingang: Die Erkennungsschritte des Morsedekoders (15 Hz):
    schritt_i: in std_logic;
    -- Der synchrone Ruecksetzeingang (aktiv auf 1):
    reset_i: in std_logic;
    -- Eingang von der Morse-Taste (aktiv auf 1):
    taster_i: in std_logic;
    -- Ausgaenge zur Darstellung eines Buchstabens auf der 7-Segment-Anzeige
    -- (inkl. Dezimalpunkt als achtem Segment, alle aktiv auf 0):
    buchstabe_o: out std_logic_vector(8 downto 1);
    -- Ausgaenge zur Auswahl aus den 4 Spalten der 7-Segment-Anzeige
    -- (aktiv auf 0):
    spalte_o: out std_logic_vector(3 downto 0);
    -- Ausgaenge zum Leuchtdiodenband, um kurzes/langes Druecken anzuzeigen
    -- (aktiv auf 1):
    leds_o: out std_logic_vector(15 downto 0)
  );
end morsedekoder;

architecture morsedekoderVerhalten of morsedekoder is

  -- Typen der verwendeten Komponenten:

  component pulserkennung
    port (
      -- Der Systemtakt (steigende Flanke zaehlt):
      clk_i: in std_logic;
      -- Freigabeeingang: Die Erkennungsschritte des Morsedekoders (15 Hz):
      schritt_i: in std_logic;
      -- Der synchrone Ruecksetzeingang (aktiv auf 1):
      reset_i: in std_logic;
      -- Eingang von der Morse-Taste (aktiv auf 1):
      taster_i: in std_logic;
      -- Ausgabe der Art eines erkannten Pulses vom Taster:
      pulsArt_o: out pulsArt_t
    );
  end component;

  component buchstabenerkennung
    port (
      -- Der Systemtakt (steigende Flanke zaehlt):
      clk_i: in std_logic;
      -- Freigabeeingang: Die Erkennungsschritte des Morsedekoders (15 Hz):
      schritt_i: in std_logic;
      -- Der synchrone Ruecksetzeingang (aktiv auf 1):
      reset_i: in std_logic;
      -- Eingabe der Art eines erkannten Pulses vom Taster:
      pulsArt_i: in pulsArt_t;
      -- Ausgabe des erkannten Buchstabens in ASCII-Darstellung:
      asciiBuchstabe_o: out character
    );
  end component;

  component siebensegmenttreiber
    port (
      -- Eingabe des erkannten Buchstabens in ASCII-Darstellung:
      asciiBuchstabe_i: in character;
      -- Ausgaenge zur Darstellung eines Buchstaben auf der 7-Segment-Anzeige
      -- (inkl. Dezimalpunkt, aktiv auf 0):
      buchstabe_o: out std_logic_vector(8 downto 1);
      -- Ausgaenge zur Auswahl aus den 4 Spalten der 7-Segment-Anzeige
      -- (aktiv auf 0):
      spalte_o: out std_logic_vector(3 downto 0)
    );
  end component;

  -- lokale Signale zum Verbinden der Komponenten:
  signal pulsArt: pulsArt_t;
  signal asciiBuchstabe: character;

begin
  -- Instantiierung der verwendeten Komponenten:

  pulserkenn: pulserkennung
    port map (
      clk_i => clk_i,
      schritt_i => schritt_i,
      reset_i => reset_i,
      taster_i => taster_i,
      pulsArt_o => pulsArt
  );

  buchstabenerkenn: buchstabenerkennung
    port map (
      clk_i => clk_i,
      schritt_i => schritt_i,
      reset_i => reset_i,
      pulsArt_i => pulsArt,
      asciiBuchstabe_o => asciiBuchstabe
  );

  siebensegmenttr: siebensegmenttreiber
    port map (
      asciiBuchstabe_i => asciiBuchstabe,
      buchstabe_o => buchstabe_o,
      spalte_o => spalte_o
  );

  -- implizite Prozesse, um Signale weiterzuverbinden:
  leds_o(15 downto 8) <=
    (others => '1') when pulsArt = lang else
    (others => '0');

  leds_o(7 downto 0) <=
    (others => '1') when pulsArt = lang or pulsArt = kurz else
    (others => '0');

end morsedekoderVerhalten;
