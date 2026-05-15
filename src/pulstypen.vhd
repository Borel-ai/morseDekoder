-- pulstypen.vhd:
-- Moduluebergreifende Datentypen zur Art der Morse-Pulse fuer den
-- vereinfachten Morse-Dekoder.
-- 
-- Jan Bredereke, 2014-2019

library ieee;
use ieee.std_logic_1164.all;

package pulstypen is
  -- ein Aufzaehlungstyp mit der Art eines erkannten Pulses vom Taster:
  type pulsArt_t is (kein, kurz, lang, pause);
  -- eine Konstante mit der Laenge des verwendeten Schieberegisters:
  constant schiebRegLaenge: integer := 7;
  -- Typ des Zustands des endlichen Automaten
  -- (ein Vektor aus sieben gleichartigen Komponenten):
  type pulsArt_vector_zustand_t is array(1 to schiebRegLaenge) of pulsArt_t;
  -- ein Teil-Array davon, das am Ende das erkannte Morsezeichen enthaelt:
  type pulsArt_vector_zeichen_t is array(1+1 to schiebRegLaenge-1) of pulsArt_t;

  -- Eine Konversionsfunktion von pulsArt_t zu character:
  function toCharacter(pulsArt: pulsArt_t)
    return character;
  -- Eine Konversionsfunktion von einem Array von pulsArt_t zu einem String:
  function toString(pulsArtVector: pulsArt_vector_zeichen_t)
    return string;
end package pulstypen;

-- Implementationen fuer die obigen Deklarationen:
package body pulstypen is
  -- Eine Konversionsfunktion von pulsArt_t zu character:
  function toCharacter(pulsArt: pulsArt_t)
    return character is
  begin
    case pulsArt is
      when kein => return '_';
      when kurz => return 'k';
      when lang => return 'l';
      when pause => return 'p';
    end case;
  end toCharacter;
  -- Eine Konversionsfunktion von einem Array von pulsArt_t zu einem String:
  function toString(pulsArtVector: pulsArt_vector_zeichen_t)
    return string is
  variable result: string(pulsArtVector'range);
  begin
    for i in pulsArtVector'range loop
      result(i) := toCharacter(pulsArtVector(i));
    end loop;
  return result;
  end toString;
end pulstypen;
