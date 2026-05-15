-- 
-- Testbench für buchstabenerkennung.vhd

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
-- Einbinden der Deklarationen moduluebergreifende Datentypen zur Art
-- der Morse-Pulse:
use work.pulstypen.all;
 
ENTITY buchstabenerkennungTb IS
END buchstabenerkennungTb;
 
ARCHITECTURE behavior OF buchstabenerkennungTb IS 
 
    -- Component Declaration for the Unit Under Test (UUT)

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
    

   --Inputs
   signal clk_i : std_logic := '0';
   signal schritt_i : std_logic := '0';
   signal reset_i : std_logic := '0';
   signal pulsArt_i: pulsArt_t := kein;

        --Outputs
   signal asciiBuchstabe: character := '-';

   -- Clock period definitions
   constant schritt_i_period : time := 66.7 ms;
   constant clk_i_period : time := schritt_i_period / 3;
 
BEGIN
 
        -- Instantiate the Unit Under Test (UUT)
   uut: buchstabenerkennung PORT MAP (
          clk_i => clk_i,
          schritt_i => schritt_i,
          reset_i => reset_i,
          pulsArt_i => pulsArt_i,
          asciiBuchstabe_o => asciiBuchstabe
        );

   -- Clock process definitions
   clk_i_process :process
   begin
                clk_i <= '0';
                wait for clk_i_period/4;
                clk_i <= '1';
                wait for clk_i_period/2;
                clk_i <= '0';
                wait for clk_i_period/4;
   end process;
 
   schritt_i_process :process
   begin
                schritt_i <= '0';
                wait for schritt_i_period/3;
                schritt_i <= '1';
                wait for schritt_i_period/6;
                schritt_i <= '0';
                wait for schritt_i_period/2;
   end process;
 

   -- Stimulus process
   stim_proc: process
   begin                
      report "===================== Beginn der Testbench =====================";

      reset_i <= '1';
      wait for 0.2 * schritt_i_period;
      reset_i <= '0';

      -- einmal den Buchstaben A = .- eingeben:
      wait for schritt_i_period;
      pulsArt_i <= kurz;
      wait for schritt_i_period;
      pulsArt_i <= lang;
      wait for schritt_i_period;
      pulsArt_i <= pause;
      wait for schritt_i_period;

      report "===================== Ende der Testbench ====================="
          severity failure;
   end process;

END;
