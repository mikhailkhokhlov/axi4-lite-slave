`ifndef _DFF_ASYNC_RST_N_
`define _DFF_ASYNC_RST_N_

module dff_async_rst_n #(parameter WIDTH = 32,
                         parameter RESET = {WIDTH{1'b0}})

                        (input                      i_clock,
                         input                      i_areset_n,
                         input                      i_en,
                         input      [(WIDTH - 1):0] i_d,
                         output reg [(WIDTH - 1):0] o_q);

  always @(posedge i_clock or negedge i_areset_n)
    if (!i_areset_n)
      o_q <= RESET;
    else if (i_en)
      o_q <= i_d;

endmodule

`endif // _DFF_ASYNC_RST_N_
