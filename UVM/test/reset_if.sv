interface reset_if(input logic clock);
  logic resetN;          // Active-low reset signal
  logic reset_asserted;  // Status signal: reset is asserted
  logic reset_released;  // Status signal: reset is de-asserted
  logic [1:0] reset_type; // Signal to indicate reset type (e.g., 00 = hard reset, 01 = soft reset)

  // Monitor reset signal and update status signals
  always @(negedge resetN or posedge resetN) begin
    if (!resetN) begin
      reset_asserted = 1;
      reset_released = 0;
    end else begin
      reset_asserted = 0;
      reset_released = 1;
    end
  end
endinterface
