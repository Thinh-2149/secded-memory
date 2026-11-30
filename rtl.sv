module circuit (
    input wire clk, reset, write_enable, read_enable, inject_enable,
    input wire [3:0] address,
    input wire [7:0] write_data,
    input wire [12:0] flip_mask,
    output reg [7:0] read_data,
    output reg valid, corrected, double_error,
    output reg [3:0] syndrome
);
    reg [12:0] words [0:15];
    reg [15:0] initialized;
    integer i;
    reg [3:0] parity_check;
    reg [12:0] stored, repaired;
    function automatic [12:0] encode(input [7:0] payload);
        reg [12:0] value;
        integer position, bit_number;
        begin
            value=0;
            {value[11:8],value[6:4],value[2]}=payload;
            for (bit_number=0;bit_number<4;bit_number=bit_number+1)
                for(position=1;position<=12;position=position+1)
                    if ((position & (1<<bit_number))!=0 && position!=(1<<bit_number))
                        value[(1<<bit_number)-1]=value[(1<<bit_number)-1]^value[position-1];
            value[12]=^value[11:0];
            encode=value;
        end
    endfunction
    always @* begin
        stored=words[address];
        parity_check=0;
        for (i=1;i<=12;i=i+1)
            if (stored[i-1]) parity_check=parity_check ^ i[3:0];
        repaired=stored;
        if ((^stored) && parity_check>0 && parity_check<=12)
            repaired=stored ^ (13'b1 << (parity_check-1));
    end
    always @(posedge clk) begin
        if (reset) begin
            initialized<=0; read_data<=0; valid<=0; corrected<=0; double_error<=0; syndrome<=0;
        end else begin
            valid <= 0;
            if (write_enable) begin
                words[address]<=encode(write_data);
                initialized[address]<=1;
            end else if (inject_enable && initialized[address]) words[address]<=stored ^ flip_mask;
            else if (read_enable && initialized[address]) begin
                valid<=1;
                syndrome<=parity_check;
                corrected<=(^stored) && parity_check<=12;
                double_error<=!(^stored) && parity_check!=0;
                read_data<=(!( ^stored) && parity_check!=0) ? 8'b0 :
                    {repaired[11:8],repaired[6:4],repaired[2]};
            end
        end
    end
endmodule
