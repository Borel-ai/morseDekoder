-- pulserkennung.vhd:
-- Die Puls-Erkennung fuer den vereinfachten Morse-Dekoder.

library IEEE;
-- Einbinden der Deklaration des Standard-Datentyps std_logic:
use IEEE.STD_LOGIC_1164.ALL;
-- Einbinden der Deklarationen moduluebergreifende Datentypen zur Art
-- der Morse-Pulse:
use work.pulstypen.all;

entity pulserkennung is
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
end pulserkennung;

architecture pulserkennungVerhalten of pulserkennung is
  -- Die zeitlichen Laengen von kurzen Impulsen, langen Impulsen und
  -- Pausen zwischen Zeichen, in Erkennungsschritten:
  constant kurzZeitMax: integer := 3;
  constant langZeitMin: integer := 5;
  constant langZeitMax: integer := 9;
  constant pauseZeit: integer := 10;

  function maximum (links, rechts: integer) return integer is
  begin
    if links > rechts then return links;
    else return rechts;
    end if;
  end maximum;

  -- Die kuerzeste darstellbare zeitliche Laenge:
  constant kuerzesteZeit: integer := 1;
  -- Die groesste darstellbare zeitliche Laenge:
  constant groessteZeit: integer := maximum(pauseZeit, langZeitMax) + 1;
  
  -- Typ des Zustands des endlichen Automaten
  -- (ein Vektor aus drei verschiedenen Komponenten):
  type zustand_t is
    record
      -- Wert von taster_i im jetzigen Durchgang (beim letzten
      -- Erkennungschritt):
      tasterJetzt: std_logic;
      -- Wert von taster_i im vorigen Durchgang (bei vorletzten
      -- Erkennungschritt):
      tasterVorher: std_logic;
      -- Die zeitliche Dauer, seit der Wert von taster_i unveraendert ist:
      tasterUnvZeit: integer range kuerzesteZeit to groessteZeit;
    end record;

  constant startZustand: zustand_t := (
    tasterJetzt => '0',
    tasterVorher => '0',
    tasterUnvZeit => groessteZeit
  );

  signal zustand: zustand_t;

begin
  zustandsUebergangsSNetzUndZSpeicher: process (clk_i) is
  begin
    if rising_edge(clk_i) then
      if reset_i = '1' then
        zustand <= startZustand;
      else
        if schritt_i = '1' then
          if zustand.tasterUnvZeit < groessteZeit then
            zustand.tasterUnvZeit <= zustand.tasterUnvZeit + 1;
          end if;
          if zustand.tasterJetzt /= zustand.tasterVorher then
            zustand.tasterUnvZeit <= kuerzesteZeit;
          end if;
          zustand.tasterVorher <= zustand.tasterJetzt;
          zustand.tasterJetzt <= taster_i;
        end if;
      end if;
    end if;
  end process;

  ausgabeSNetz: process (zustand) is
  begin
    pulsArt_o <= kein;
    if zustand.tasterVorher = '1' and zustand.tasterJetzt = '0' then
      if zustand.tasterUnvZeit <= kurzZeitMax then
        pulsArt_o <= kurz;
      elsif zustand.tasterUnvZeit >= langZeitMin and
            zustand.tasterUnvZeit <= langZeitMax then
        pulsArt_o <= lang;
      end if;
    elsif zustand.tasterJetzt = '0' then
      if zustand.tasterUnvZeit = pauseZeit then
        pulsArt_o <= pause;
      end if;
    end if;
  end process;

end pulserkennungVerhalten;
