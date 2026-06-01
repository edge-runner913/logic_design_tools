module M125(
    input clk,
    input rst_n,
    output reg signal_out
);
    reg [26:0] counter;
    always @(posedge clk, negedge rst_n) begin
        signal_out <= 0;
        if (!rst_n) begin
            counter <= 0;
        end else if (counter == 12_500_000 - 1) begin 
            counter <= 0;
            signal_out <= 1;
        end else begin
            counter <= counter + 1;
        end 
    end
endmodule