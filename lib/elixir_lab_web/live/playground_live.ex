defmodule ElixirLabWeb.PlaygroundLive do
  use ElixirLabWeb, :live_view

  defp challenges do
    [
      %{
        id: 1,
        title: "基礎: 数値の計算",
        description: "Elixirでは数値の計算が簡単にできます。 `1 + 1` と入力して実行してみましょう。",
        check: fn val -> val == 2 end,
        expected: "2"
      },
      %{
        id: 2,
        title: "文字列: 結合",
        description: "文字列の結合には `<>` 演算子を使います。 `\"Hello, \" <> \"Elixir\"` と入力してみましょう。",
        check: fn val -> val == "Hello, Elixir" end,
        expected: "\"Hello, Elixir\""
      },
      %{
        id: 3,
        title: "リスト: 合計",
        description: "リスト `[1, 2, 3]` の合計を `Enum.sum/1` 関数を使って求めてみましょう。",
        check: fn val -> val == 6 end,
        expected: "6"
      },
      %{
        id: 4,
        title: "マップ: 値の取得",
        description: "マップ `%{name: \"Elixir\"}` から名前を取り出してみましょう。 `%{name: \"Elixir\"}.name` と入力してみてください。",
        check: fn val -> val == "Elixir" end,
        expected: "\"Elixir\""
      },
      %{
        id: 5,
        title: "パイプ: 処理の連結",
        description: "パイプ演算子 `|>` を使って、 `[1, 2, 3]` を 2倍にしてから合計しましょう。 `[1, 2, 3] |> Enum.map(fn x -> x * 2 end) |> Enum.sum()` と入力してみましょう。",
        check: fn val -> val == 12 end,
        expected: "12"
      }
    ]
  end

  def mount(_params, _session, socket) do
    {:ok, assign(socket,
      code: "",
      result: nil,
      error: nil,
      current_step: 1,
      challenges: challenges(),
      completed_steps: [],
      course_finished: false
    )}
  end

  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-gray-50 py-8 px-4 sm:px-6 lg:px-8">
      <div class="max-w-6xl mx-auto">
        <header class="mb-8 flex justify-between items-end">
          <div>
            <h1 class="text-3xl font-extrabold text-gray-900 tracking-tight">
              Elixir Lab <span class="text-indigo-600">Course</span>
            </h1>
            <p class="mt-2 text-sm text-gray-600">
              各課題の指示に従ってコードを入力し、Elixirの基礎を学びましょう。
            </p>
          </div>
          <div class="flex flex-col items-end gap-2">
            <div class="flex gap-2">
              <.link href="/" class="btn btn-ghost btn-sm">ホーム</.link>
              <.link href="/users/settings" class="btn btn-ghost btn-sm">設定</.link>
            </div>
            <div class="flex gap-1 mt-2">
              <%= for step <- 1..length(@challenges) do %>
                <div class={[
                  "w-8 h-2 rounded-full transition-colors",
                  step == @current_step && "bg-indigo-600",
                  step < @current_step && "bg-green-500",
                  step > @current_step && "bg-gray-300"
                ]}></div>
              <% end %>
            </div>
          </div>
        </header>

        <main class="grid grid-cols-1 lg:grid-cols-3 gap-8">
          <!-- Challenge Description -->
          <div class="lg:col-span-1 space-y-6">
            <div class="bg-white rounded-xl shadow-md border border-gray-200 p-6">
              <%= if @course_finished do %>
                <div class="text-center py-6">
                  <div class="text-5xl mb-4">🎉</div>
                  <h2 class="text-2xl font-bold text-gray-900 mb-2">全課題クリア！</h2>
                  <p class="text-gray-600 mb-6">おめでとうございます！Elixirの基礎をマスターしました。</p>
                  <button phx-click="reset_course" class="btn btn-primary w-full shadow-lg">もう一度挑戦する</button>
                </div>
              <% else %>
                <% challenge = Enum.at(@challenges, @current_step - 1) %>
                <span class="inline-block px-3 py-1 bg-indigo-100 text-indigo-700 text-xs font-bold rounded-full mb-4 uppercase tracking-wider">
                  Challenge <%= challenge.id %>
                </span>
                <h2 class="text-xl font-bold text-gray-900 mb-3"><%= challenge.title %></h2>
                <div class="prose prose-sm text-gray-600 leading-relaxed mb-6">
                  <%= challenge.description %>
                </div>

                <div class="bg-indigo-50 rounded-lg p-4 border border-indigo-100">
                  <h3 class="text-xs font-bold text-indigo-800 uppercase mb-2">期待される結果</h3>
                  <code class="text-sm font-mono text-indigo-900"><%= challenge.expected %></code>
                </div>
              <% end %>
            </div>

            <div class="bg-gray-900 rounded-xl p-6 text-white shadow-lg">
              <h3 class="text-sm font-bold uppercase text-gray-400 mb-4 tracking-widest">Tips</h3>
              <ul class="text-xs space-y-3 text-gray-300 list-disc pl-4">
                <li>Elixirは関数型言語です。</li>
                <li>不変性(Immutability)を大切にします。</li>
                <li>パイプ演算子 <code>|></code> は処理を左から右へ流します。</li>
              </ul>
            </div>
          </div>

          <!-- Editor & Output -->
          <div class="lg:col-span-2 space-y-8">
            <div class="grid grid-cols-1 gap-8 h-[calc(100vh-320px)]">
              <!-- Editor Section -->
              <div class="flex flex-col rounded-xl shadow-lg bg-[#282c34] overflow-hidden border border-gray-700">
                <div class="bg-[#21252b] px-4 py-2 border-b border-gray-700 flex justify-between items-center">
                  <span class="text-xs font-medium text-gray-400 uppercase tracking-wider">Editor (play.ex)</span>
                  <div class="flex space-x-1.5">
                    <div class="w-2.5 h-2.5 rounded-full bg-red-400"></div>
                    <div class="w-2.5 h-2.5 rounded-full bg-yellow-400"></div>
                    <div class="w-2.5 h-2.5 rounded-full bg-green-400"></div>
                  </div>
                </div>
                <form phx-change="execute" class="flex-grow flex">
                  <textarea
                    name="code"
                    spellcheck="false"
                    class="flex-grow bg-transparent text-gray-200 font-mono p-6 resize-none focus:outline-none text-sm leading-relaxed"
                    placeholder="# コードを入力してください..."
                  ><%= @code %></textarea>
                </form>
              </div>

              <!-- Result Section -->
              <div class="flex flex-col rounded-xl shadow-lg bg-white overflow-hidden border border-gray-200">
                <div class="bg-gray-50 px-4 py-2 border-b border-gray-200 flex justify-between items-center">
                  <span class="text-xs font-medium text-gray-500 uppercase tracking-wider">Output / Result</span>
                  <%= if @error do %>
                    <span class="badge badge-error badge-xs">Error</span>
                  <% else %>
                    <span class="badge badge-success badge-xs">Success</span>
                  <% end %>
                </div>
                <div class="flex-grow p-6 font-mono text-sm overflow-auto">
                  <%= if @error do %>
                    <div class="bg-red-50 border border-red-100 rounded-lg p-4">
                      <pre class="text-red-600 whitespace-pre-wrap"><%= @error %></pre>
                    </div>
                  <% else %>
                    <div class="bg-gray-50 border border-gray-100 rounded-lg p-4 h-full relative">
                      <pre class="text-indigo-700 whitespace-pre-wrap"><%= @result || "# 結果がここに表示されます" %></pre>
                      
                      <% challenge = Enum.at(@challenges, @current_step - 1) %>
                      <%= if !@course_finished && @result && challenge.expected == @result do %>
                        <div class="absolute inset-0 flex items-center justify-center bg-green-500/10 backdrop-blur-[1px] rounded-lg">
                           <button phx-click="next_step" class="btn btn-success shadow-xl animate-bounce">
                             正解！次へ進む →
                           </button>
                        </div>
                      <% end %>
                    </div>
                  <% end %>
                </div>
              </div>
            </div>
          </div>
        </main>
      </div>
    </div>
    """
  end

  def handle_event("execute", %{"code" => code}, socket) do
    {result, error, _val} =
      try do
        {value, _binding} = Code.eval_string(code)
        {inspect(value, pretty: true), nil, value}
      rescue
        e ->
          {nil, Exception.message(e), nil}
      catch
        kind, reason ->
          {nil, "#{kind}: #{inspect(reason)}", nil}
      end

    {:noreply, assign(socket, code: code, result: result, error: error)}
  end

  def handle_event("next_step", _params, socket) do
    next_step = socket.assigns.current_step + 1
    total_challenges = length(challenges())

    if next_step > total_challenges do
      {:noreply,
       assign(socket,
         course_finished: true,
         result: nil,
         code: "",
         error: nil
       )}
    else
      {:noreply,
       assign(socket,
         current_step: next_step,
         result: nil,
         code: "",
         error: nil
       )}
    end
  end

  def handle_event("reset_course", _params, socket) do
    {:noreply, assign(socket,
      current_step: 1,
      course_finished: false,
      result: nil,
      code: "",
      error: nil
    )}
  end
end
