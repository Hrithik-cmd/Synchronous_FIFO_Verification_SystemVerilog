class transaction;
    rand bit rst;
    rand bit wr_en;
    rand bit rd_en;
    rand bit [7:0] din;
         bit [7:0] dout;
         bit full;
         bit empty;
    constraint reset_disable{
        rst == 1'b0;
    };
endclass