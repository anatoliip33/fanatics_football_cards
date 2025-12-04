defmodule SubjectManagerWeb.AdminSubjectLive.Index do
  use SubjectManagerWeb, :live_view

  alias SubjectManager.Subjects
  import SubjectManagerWeb.CustomComponents

  def mount(_params, _session, socket) do
    if connected?(socket) do
      Subjects.subscribe()
    end

    socket =
      socket
      |> assign(:page_title, "Listing Subjects")
      |> stream(:subjects, Subjects.list_subjects())

    {:ok, socket}
  end

  def render(assigns) do
    ~H"""
    <div class="admin-index">
      <.header>
        {@page_title}
        <:actions>
          <.link navigate={~p"/admin/subjects/new"} class="button">
            New Subject
          </.link>
        </:actions>
      </.header>
      <.table id="subjects" rows={@streams.subjects}>
        <:col :let={{_dom_id, subject}} label="Name">
          <.link navigate={~p"/subjects/#{subject}"}>
            {subject.name}
          </.link>
        </:col>
        <:col :let={{_dom_id, subject}} label="Team">
          {subject.team}
        </:col>
        <:col :let={{_dom_id, subject}} label="Position">
          <.badge status={subject.position} />
        </:col>
        <:action :let={{_dom_id, subject}}>
          <.link navigate={~p"/admin/subjects/#{subject}/edit"}>
            Edit
          </.link>
        </:action>
        <:action :let={{dom_id, subject}}>
          <.link phx-click={delete_and_hide(dom_id, subject)} data-confirm="Are you sure?">
            Delete
          </.link>
        </:action>
      </.table>
    </div>
    """
  end

  def handle_event("delete", %{"id" => id}, socket) do
    subject = Subjects.get_subject!(id)

    {:ok, _} = Subjects.delete_subject(subject)

    {:noreply, stream_delete(socket, :subjects, subject)}
  end

  def handle_info({:subject_created, subject}, socket) do
    {:noreply, stream_insert(socket, :subjects, subject, at: 0)}
  end

  def handle_info({:subject_updated, subject}, socket) do
    {:noreply, stream_insert(socket, :subjects, subject)}
  end

  def handle_info({:subject_deleted, subject}, socket) do
    {:noreply, stream_delete(socket, :subjects, subject)}
  end

  def delete_and_hide(dom_id, subject) do
    JS.push("delete", value: %{id: subject.id})
    |> JS.hide(to: "##{dom_id}", transition: "fade-out")
  end
end
