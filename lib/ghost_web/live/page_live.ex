defmodule GhostWeb.PageLive do
  use GhostWeb, :live_view

  def maze do
    [
      ~w[ * * * * * * * # * * * * * * * ],
      ~w[ * # * # # # * * * # * # * # * ],
      ~w[ * * * # * # # # # # * # * * * ],
      ~w[ * # # # * * * * * * * # # # * ],
      ~w[ * # * # * # # x # # * * * # * ],
      ~w[ * * * # * # x x x # * # * # * ],
      ~w[ * # * # * # x x x # * # * * * ],
      ~w[ * # * * * # # # # # * # * # * ],
      ~w[ * # # # * * * * * * * # # # * ],
      ~w[ * * * # * # # # # # * # * * * ],
      ~w[ * # * # * # * - * # # # * # * ],
      ~w[ * * * * * * * # * * * * * * * ]
    ]
  end

  def render(assigns) do
    d = "M #{assigns[:gx] * 24 + assigns[:xbase] - 6} #{assigns[:gy] * 24 + assigns[:ybase] + 10} A 6 14 0 0 1 #{assigns[:gx] * 24 + assigns[:xbase] + 6} #{assigns[:gy] * 24 + assigns[:ybase] + 10}"
    ~H"""
    <svg phx-window-keydown="keydown" phx-window-keyup="keyup" width="395" height="360" style="background:black">
      <image x="0" y="0" width="396" height="396" href="/images/maze.svg" />
      <%= Enum.map(@pellets, fn [j, i] -> %>
        <circle cx={i * 24 + @xbase} cy={j * 24 + @ybase} r="3" style="fill:orange" />
      <% end) %>
      <circle id="pacman-up" cx={@x * 24 + @xbase} cy={@y * 24 + @ybase} r="4" />
      <path d={d} style="fill:red" />
      <circle cx={@gx * 24 + @xbase - 2} cy={@gy * 24 + @ybase + 1} r="1" style="fill:white" />
      <circle cx={@gx * 24 + @xbase + 2} cy={@gy * 24 + @ybase + 1} r="1" style="fill:white" />
    </svg>
    """
  end

  def initPellets(m) do
    m
    |> Enum.with_index()
    |> Enum.flat_map(fn {row, ridx} ->
      row
      |> Enum.with_index()
      |> Enum.map(fn {c, cidx} ->
        if c == "*", do: [ridx, cidx]
      end)
      |> Enum.filter(fn pair -> pair != []  and pair != nil end)
    end)
  end

  def initWalls(m) do
    m
    |> Enum.with_index()
    |> Enum.flat_map(fn {row, ridx} ->
      row
      |> Enum.with_index()
      |> Enum.map(fn {c, cidx} ->
        if c != "*" and c != "x", do: [ridx, cidx]
      end)
      |> Enum.filter(fn pair -> pair != []  and pair != nil end)
    end)
  end


  def handle_event("keydown", %{"key" => _key}, socket) do
    {:noreply, socket}
  end

  def handle_event("keyup", %{"key" => _key}, socket) do
    {:noreply, socket}
  end

  def handle_info(:tick, socket) do
    %{gx: gx, gy: gy} = GenServer.call(socket.assigns[:ghost], :tick)
    Process.send_after(self(), :tick, 1000)
    {:noreply, assign(socket, :gy, gy - 1) |> assign(:gx, gx - 1)}
  end

  def mount(_params, _session, socket) do
    Process.send_after(self(), :tick, 1000)
    gx = 8
    gy = 7
    {
      :ok,
      assign(
        socket,
        xbase: 30, ybase: 66,
        x: 7, y: 10,
        gx: gx - 1, gy: gy - 1,
        pellets: initPellets(maze()),
        ghost: GenServer.start_link(GhostWeb.Ghost, initWalls(maze())) |> elem(1)
      )}
  end
end
