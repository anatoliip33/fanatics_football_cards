defmodule SubjectManagerWeb.SubjectLive.Index do
  use SubjectManagerWeb, :live_view

  alias SubjectManager.Subjects

  def mount(_params, _session, socket) do
    {:ok, socket}
  end

  def handle_params(params, _uri, socket) do
    if connected?(socket) do
      Subjects.subscribe()
    end

    page = (params["page"] || "1") |> String.to_integer()
    offset = (page - 1) * 3

    params =
      params
      |> IO.inspect()
      |> Map.delete("page")

    subjects_count = Subjects.subjects_count(params)

    socket =
      socket
      |> stream(:subjects, Subjects.filter_subjects(params, offset), reset: true)
      |> assign(:form, to_form(params))
      |> assign(:params, params |> Map.put(:page, page))
      |> assign(:subjects_count, subjects_count)

    {:noreply, socket}
  end

  def render(assigns) do
    ~H"""
    <div class="subject-index">
      <.filter_form form={@form} />
      <div class="subjects" id="subjects" phx-update="stream">
        <div id="empty" class="no-results only:block hidden">
          No subjects found. Try changing your filters.
        </div>
        <.subject :for={{dom_id, subject} <- @streams.subjects} subject={subject} dom_id={dom_id} />
      </div>
      <pagination>
        <.link
          :if={@params.page > 1}
          patch={~p"/subjects?#{%{@params | page: @params.page - 1}}"}
        >
          Previous
        </.link>
        <.link
          :if={more_pages?(@params.page, @subjects_count)}
          patch={~p"/subjects?#{%{@params | page: @params.page + 1}}"}
        >
          Next
        </.link>
      </pagination>
    </div>
    """
  end

  attr(:subject, SubjectManager.Subjects.Subject, required: true)
  attr(:dom_id, :string, required: true)

  def subject(assigns) do
    ~H"""
    <.link navigate={~p"/subjects/#{@subject}"} id={@dom_id}>
      <div class="card">
        <img src={@subject.image_path} />
        <h2>{@subject.name}</h2>
        <div class="details">
          <div class="team">
            {@subject.team}
          </div>
          <.badge status={@subject.position} />
        </div>
      </div>
    </.link>
    """
  end

  attr(:form, Phoenix.HTML.Form, required: true)

  def filter_form(assigns) do
    ~H"""
    <.form for={@form} id="filter-form" phx-change="filter">
      <.input field={@form[:q]} placeholder="Search..." autocomplete="off" />
      <.input
        type="select"
        field={@form[:position]}
        prompt="Position"
        options={[
          Forward: "forward",
          Midfielder: "midfielder",
          Winger: "winger",
          Defender: "defender",
          Goalkeeper: "goalkeeper"
        ]}
      />
      <.input
        type="select"
        field={@form[:sort_by]}
        prompt="Sort By"
        options={[
          Name: "name",
          Team: "team",
          Position: "position"
        ]}
      />

      <.link patch={~p"/subjects"}>
        Reset
      </.link>
    </.form>
    """
  end

  def handle_event("filter", params, socket) do
    params =
      params
      |> Map.take(~w(q position sort_by))
      |> Map.reject(fn {_, v} -> v == "" end)

    socket = push_patch(socket, to: ~p"/subjects?#{params}")

    {:noreply, socket}
  end

  def handle_info({:subject_created, subject}, socket) do
    {:noreply, stream_insert(socket, :subjects, subject, at: -1)}
  end

  def handle_info({:subject_updated, subject}, socket) do
    {:noreply, stream_insert(socket, :subjects, subject)}
  end

  def handle_info({:subject_deleted, subject}, socket) do
    {:noreply, stream_delete(socket, :subjects, subject)}
  end

  defp more_pages?(page, subject_count) do
    "#{page}" |> String.to_integer() |> Kernel.*(3) < subject_count
  end
end
