module test;
    reg clk=0,reset=1,write_enable=0,read_enable=0,inject_enable=0;
    reg [3:0] address=0;
    reg [7:0] write_data=0;
    reg [12:0] flip_mask=0;
    wire [7:0] read_data;
    wire valid,corrected,double_error;
    wire [3:0] syndrome;
    circuit dut(.*);
    always #5 clk=~clk;
    task tick; begin @(posedge clk); #1; end endtask
    task attempt(input [7:0] value,input [12:0] mask,input single_error,detected);
        begin
            write_data=value; write_enable=1; tick; write_enable=0;
            if(mask!=0) begin flip_mask=mask; inject_enable=1; tick; inject_enable=0; end
            read_enable=1; tick; read_enable=0;
            if(!valid || corrected!==single_error || double_error!==detected || (!detected && read_data!==value))
                $fatal(1,"SECDED byte %h mask %h",value,mask);
        end
    endtask
    integer value,i,j;
    initial begin
        $dumpfile("trace.vcd"); $dumpvars(0,test);
        tick; reset=0;
        read_enable=1; tick; if(valid) $fatal(1,"uninitialized read"); read_enable=0;
        for(value=0;value<256;value=value+1) begin
            address=value[3:0]; attempt(value,0,0,0);
            for(i=0;i<13;i=i+1) begin
                attempt(value,13'b1<<i,1,0);
                for(j=i+1;j<13;j=j+1) attempt(value,(13'b1<<i)|(13'b1<<j),0,1);
            end
        end
        $display("PASS 23552 clean and faulted words"); $finish;
    end
endmodule
