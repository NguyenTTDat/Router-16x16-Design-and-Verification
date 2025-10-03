//`timescale 1ns / 1ps

interface router_io(input bit clock);
    logic reset_n;
    logic [15:0] din;
    logic [15:0] frame_n;
    logic [15:0] valid_n;
    logic [15:0] dout;
    logic [15:0] busy_n;
    logic [15:0] valido_n;
    logic [15:0] frameo_n;
    logic [255:0] grant_out;
    clocking cb @(posedge clock);
        default input #1ns output #1ns;
            output reset_n;
            output din;
            output frame_n;
            output valid_n;
            input dout;
            input busy_n;
            input valido_n;
            input frameo_n;
            input grant_out;
    endclocking 
    modport TB(clocking cb, output reset_n);
endinterface 
