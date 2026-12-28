`timescale 1ns/1ps
import fifo_pkg::*;
module testbench();
    bit clk;
    always #5 clk = ~clk;

    fifo_interface intf(clk);
    mailbox #(transaction) gen_drv;
    mailbox #(transaction) mon_scb;
    mailbox #(transaction) mon_reff;
    mailbox #(transaction) reff_scb;
    generator gen;
    driver drv;
    monitor mon;
    fifo_reff reff;
    scoreboard scb;

    int transaction_count = 100;
    event test_done;

    sync_fifo dut(
        .clk(intf.clk),.rst(intf.rst),.wr_en(intf.wr_en),.rd_en(intf.rd_en),
        .din(intf.din),.dout(intf.dout),.full(intf.full),.empty(intf.empty)
    );

    initial begin
        gen_drv = new();
        mon_scb = new();
        mon_reff = new();
        reff_scb = new();
        gen = new(gen_drv, transaction_count);
        drv = new(gen_drv, intf);
        mon = new(mon_scb, mon_reff, intf);
        reff = new(mon_reff, reff_scb);
        scb = new(mon_scb, reff_scb, transaction_count, test_done);
        
        fork
            drv.run();
            mon.run();
            reff.run();
            scb.run();
        join_none

        gen.run();
        @(test_done);
        scb.report();
        $display("======== Test Completed ========");
        $finish;
    end
endmodule