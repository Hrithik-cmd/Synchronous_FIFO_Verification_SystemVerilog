class driver;
    transaction tr;
    mailbox #(transaction) gen_drv;
    virtual fifo_interface.driver vif;
    function new(
        mailbox #(transaction) gen_drv,
        virtual fifo_interface.driver vif
    );
        this.gen_drv = gen_drv;
        this.vif = vif;
    endfunction

    task run();
        forever begin
            gen_drv.get(tr);
        //waits for the negative edge of clock
            @(negedge vif.clk);
                vif.rst = tr.rst;
                vif.wr_en = tr.wr_en;
                vif.rd_en = tr.rd_en;
                vif.din = tr.din;
        end
    endtask
endclass