-- siebensegmenttreiber.vhd:
-- Die Umsetzung eines Buchstabens auf der Siebensegment-Anzeige
-- fuer den vereinfachten Morse-Dekoder.

library IEEE;
-- Einbinden der Deklaration des Standard-Datentyps std_logic:
use IEEE.STD_LOGIC_1164.ALL;

entity siebensegmenttreiber is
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
end siebensegmenttreiber;

architecture siebensegmenttreiberVerhalten of siebensegmenttreiber is

begin
  -- Uebersetzung von character-Typ in 7-Segment-Muster:
  -- (Element buchstabe_o(8) ist der Dezimalpunkt und immer ausgeschaltet.)
  schaltnetz: 
  with asciiBuchstabe_i select
    buchstabe_o <=
      "10001000" when 'A',
      "10000011" when 'B',
      "10100111" when 'C',
      "10100001" when 'D',
      "10000110" when 'E',
      "10001110" when 'F',
      "10010000" when 'G',
      "10001011" when 'H',
      "11111010" when 'I',
      "11100000" when 'J',
      "10001010" when 'K',
      "11000111" when 'L',
      "11001000" when 'M',
      "10101011" when 'N',
      "10100011" when 'O',
      "10001100" when 'P',
      "10010100" when 'Q',
      "10101111" when 'R',
      "10110011" when 'S',
      "10000111" when 'T',
      "11100011" when 'U',
      "11000001" when 'V',
      "10000001" when 'W',
      "10001001" when 'X',
      "10010001" when 'Y',
      "11100100" when 'Z',
      "11000000" when '0',
      "11111001" when '1',
      "10100100" when '2',
      "10110000" when '3',
      "10011001" when '4',
      "10010010" when '5',
      "10000010" when '6',
      "11111000" when '7',
      "10000000" when '8',
      "10010000" when '9',
      "10111111" when others; -- Anzeige: '-'

  -- Aktiviert nur Spalte 0 (rechts) von den vier Spalten der 
  -- 7-Segment-Anzeige:
  spalte_o <= (0 => '0', others => '1');

end siebensegmenttreiberVerhalten;
