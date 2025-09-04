defmodule GhostWeb.Ghost do
  use GenServer

  def moves do
    [
      {LEFT, -1, 0},
      {RIGHT, 1, 0},
    ]
  end

  def init(walls) do
    {:ok, %{gx: 8, gy: 7, st: MOVING_OUT, stp: nil, dir: nil, walls: walls}}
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
      %{
        state |
        gy: gy,
        st: (if gy == 4, do: CHASING, else: MOVING_OUT),
        stp: (if gy == 4, do: NEEDS_CHANGE, else: nil)
      }
    }
  end

  def handle_call(:tick, _from, %{gx: gx, gy: gy, stp: stp, dir: dir, walls: walls} = state) do
    {dir, x, y} =
      if stp == NEEDS_CHANGE do
        Enum.random(moves())
      else
        Enum.find(moves(), fn move -> elem(move,0) == dir end)
      end

    if [gx + x, gy + y] in walls do
      IO.inspect("===== HIT WALL")
    end

    {
      :reply,
      %{gx: gx, gy: gy},
      %{state | gy: gy + y, gx: gx + x, dir: dir, stp: nil}
    }
  end

end
