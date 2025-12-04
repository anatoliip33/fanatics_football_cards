defmodule SubjectManagerWeb.SubjectLive.Show do
  alias SubjectManager.Subjects
  use SubjectManagerWeb, :live_view

  alias SubjectManager.Subjects

  def mount(_params, _session, socket) do
    {:ok, socket}
  end

  def handle_params(%{"id" => id}, _uri, socket) do
    subject = Subjects.get_subject!(id)

    socket =
      socket
      |> assign(:subject, subject)
      |> assign(:page_title, subject.name)

    {:noreply, socket}
  end

  def render(assigns) do
    ~H"""
    <div class="subject-show">
      <div class="subject">
        <img src={@subject.image_path} />
        <section>
          <.badge status={@subject.position} />
          <header>
            <h2>{@subject.name}</h2>
            <h3>
              {@subject.team}
            </h3>
          </header>
          <div class="desciption">
            {@subject.bio}
          </div>
        </section>
      </div>
    </div>
    """
  end
end
