defmodule GhostWeb.Ghost do
  use GenServer

  def init(_params) do
    {:ok, %{gx: 8, gy: 7, st: MOVING_OUT}}
  end

  def handle_call(:tick, _from, %{gx: gx, gy: gy, st: MOVING_OUT} = state) do
    gy =
      if gy > 4 do
        gy - 1
      else
        gy
      end
    {
      :reply,
      %{gx: gx, gy: gy},
      %{state | gy: gy, st: (if gy == 4, do: CHASING, else: MOVING_OUT)}
    }
  end

  def handle_call(:tick, _from, %{gx: gx, gy: gy} = state) do
    IO.puts("CHASING")
    {
      :reply,
      %{gx: gx, gy: gy},
      %{state | gy: gy, gx: gx}
    }
  end

end
