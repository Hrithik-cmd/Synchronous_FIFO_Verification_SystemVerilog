interface fifo_interface(input logic clk);
    logic rst;
    logic wr_en;
    logic rd_en;
    logic [7:0] din;
    logic [7:0] dout;
    logic full;
    logic empty;

    modport driver (
    input clk, //reads
    output rst, wr_en, rd_en, din //drives
    );

    clocking mon_cb @(posedge clk);
        default input #0; //need clarification
        input rst, wr_en, rd_en, din, dout, full, empty;
    endclocking

    modport monitor (
        clocking mon_cb
    );
endinterface