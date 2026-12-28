class monitor;
    transaction tr;
    mailbox #(transaction) mon_scb;
    mailbox #(transaction) mon_reff;
    virtual fifo_interface.monitor vif;
    function new(
        mailbox #(transaction) mon_scb,
        mailbox #(transaction) mon_reff,
        virtual fifo_interface.monitor vif
    );
        this.mon_scb = mon_scb;
        this.mon_reff = mon_reff;
        this.vif = vif;
    endfunction
    task run();
        forever begin
            tr = new();
                @(vif.mon_cb);
                tr.rst = vif.mon_cb.rst;
                tr.wr_en = vif.mon_cb.wr_en;
                tr.rd_en = vif.mon_cb.rd_en;
                tr.din = vif.mon_cb.din;
                tr.dout = vif.mon_cb.dout;
                tr.full = vif.mon_cb.full;
                tr.empty = vif.mon_cb.empty;

                mon_reff.put(tr);
                mon_scb.put(tr);
        end
    endtask
endclass