-- buchstabenerkennung.vhd:
-- Die Buchstaben-Erkennung fuer den vereinfachten Morse-Dekoder.

library IEEE;
-- Einbinden der Deklaration des Standard-Datentyps std_logic:
use IEEE.STD_LOGIC_1164.ALL;
-- Einbinden der Deklarationen moduluebergreifende Datentypen zur Art
-- der Morse-Pulse:
use work.pulstypen.all;

entity buchstabenerkennung is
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
end buchstabenerkennung;

architecture buchstabenerkennungVerhalten of buchstabenerkennung is
  -- Der Startzustand des endlichen Automaten. (Die Definition des
  -- Typs davon steht in der Datei pulstypen.vhd, weil sie in mehreren
  -- Dateien benoetigt wird.)
  constant startZustand: pulsArt_vector_zustand_t := (others => kein);

  -- Der Zustand des endlichen Automatens besteht aus dem Inhalt eines
  -- siebenstelligen Schieberegisters. Position 1 enthaelt das neueste Datum,
  -- Position 7 das aelteste Datum. Wenn das neueste Datum auf Position 1 den
  -- Wert "pause" enthaelt, dann ist das Einlesen der Impulse eines Buchstabens
  -- fertig. Wenn das noch nicht so ist, aber das aelteste Datum auf
  -- Position 7 schon durch Schieben einen Wert bekommen hat, dann ist
  -- das Schieberegister uebergelaufen, weil zu viele Impulse fuer einen
  -- Buchstaben kamen, und es kann kein gueltiger Buchstabe mehr erkannt
  -- werden.
  signal zustand: pulsArt_vector_zustand_t;

begin
  zustandsUebergangsSNetzUndZSpeicher: process (clk_i) is
  begin
    if rising_edge(clk_i) then
      if reset_i = '1' then
        zustand <= startZustand;
      else
        -- Falls Freigabe fuer einen Morseerkennungsschritt, ...
        if schritt_i = '1' then
          -- und ausserdem nur, falls gerade ein Puls erkannt wurde, ...
          if pulsArt_i /= kein then
            -- ... dann mache ernsthaft etwas:
            -- Falls noch keinen gueltigen Buchstaben erkannt, ...
            if zustand(1) /= pause then
              -- dann schiebe den naechsten Impuls in das Schieberegister, ...
              zustand <= pulsArt_i & zustand(1 to schiebRegLaenge-1);
            else
              -- sonst ist dies der erste Impuls eines neuen Buchstabens,
              -- so dass wir den Startzustand des Schieberegisters nehmen
              -- und gleich den ersten Impuls hineinschieben.
              zustand <= pulsArt_i & startZustand(1 to schiebRegLaenge-1);
            end if;
          end if;
        end if;
      end if;
    end if;
  end process;

  ausgabeSNetz: process (zustand) is
  type zustandString_t is array (2 to schiebRegLaenge-1) of character;
  variable zustandString: zustandString_t;
  variable buchstabe: pulsArt_vector_zeichen_t;
  begin
    -- Falls der Buchstabe noch nicht fertig erkannt wurde, oder falls
    -- das Schieberegister ohne Erfolg vollgelaufen ist, dann ...
    if zustand(1) /= pause or zustand(schiebRegLaenge) /= kein then
      -- ... zeige einen ungueltigen Buchstaben an.
      asciiBuchstabe_o <= '-';
    else
      -- Sonst wurde ein gueltiger Buchstabe erkannt:
      -- (Das Folgende benoetigt leider die beiden expliziten Typ-Casts,
      -- VHDL ist hier sehr "streng".)
      buchstabe := pulsArt_vector_zeichen_t(zustand(1+1 to schiebRegLaenge-1));
      zustandString := zustandString_t(toString(buchstabe));
      case zustandString is
      -- Anmerkung: Wegen einer Beschraenkung des Compilers muessen wir
      -- hier leider die String-Konstanten direkt verwenden und koennen nicht
      -- eine Array-Konstante wie (lang, kurz, kein, kein, kein) verwenden.
      when "lk___" => asciiBuchstabe_o <= 'A';
      when "kkkl_" => asciiBuchstabe_o <= 'B';
      when "klkl_" => asciiBuchstabe_o <= 'C';
      when "kkl__" => asciiBuchstabe_o <= 'D';
      when "k____" => asciiBuchstabe_o <= 'E';
      when "klkk_" => asciiBuchstabe_o <= 'F';
      when "kll__" => asciiBuchstabe_o <= 'G';
      when "kkkk_" => asciiBuchstabe_o <= 'H';
      when "kk___" => asciiBuchstabe_o <= 'I';
      when "lllk_" => asciiBuchstabe_o <= 'J';
      when "lkl__" => asciiBuchstabe_o <= 'K';
      when "kklk_" => asciiBuchstabe_o <= 'L';
      when "ll___" => asciiBuchstabe_o <= 'M';
      when "kl___" => asciiBuchstabe_o <= 'N';
      when "lll__" => asciiBuchstabe_o <= 'O';
      when "kllk_" => asciiBuchstabe_o <= 'P';
      when "lkll_" => asciiBuchstabe_o <= 'Q';
      when "klk__" => asciiBuchstabe_o <= 'R';
      when "kkk__" => asciiBuchstabe_o <= 'S';
      when "l____" => asciiBuchstabe_o <= 'T';
      when "lkk__" => asciiBuchstabe_o <= 'U';
      when "lkkk_" => asciiBuchstabe_o <= 'V';
      when "llk__" => asciiBuchstabe_o <= 'W';
      when "lkkl_" => asciiBuchstabe_o <= 'X';
      when "llkl_" => asciiBuchstabe_o <= 'Y';
      when "kkll_" => asciiBuchstabe_o <= 'Z';
      when "lllll" => asciiBuchstabe_o <= '0';
      when "llllk" => asciiBuchstabe_o <= '1';
      when "lllkk" => asciiBuchstabe_o <= '2';
      when "llkkk" => asciiBuchstabe_o <= '3';
      when "lkkkk" => asciiBuchstabe_o <= '4';
      when "kkkkk" => asciiBuchstabe_o <= '5';
      when "kkkkl" => asciiBuchstabe_o <= '6';
      when "kkkll" => asciiBuchstabe_o <= '7';
      when "kklll" => asciiBuchstabe_o <= '8';
      when "kllll" => asciiBuchstabe_o <= '9';
      when others => asciiBuchstabe_o <= '-';
      end case;
    end if;
  end process;

end buchstabenerkennungVerhalten;
