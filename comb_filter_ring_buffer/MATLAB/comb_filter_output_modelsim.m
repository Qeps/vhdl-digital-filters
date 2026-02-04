fs = 10000;
DELAY = 200;
L = 1;

x = readmatrix('input_signal.txt');
y = readmatrix('output_vhdl.txt');

analyze_comb_from_vhdl(x, y, fs, DELAY);