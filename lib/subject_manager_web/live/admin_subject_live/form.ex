defmodule SubjectManagerWeb.AdminSubjectLive.Form do
  alias SubjectManager.Subjects
  use SubjectManagerWeb, :live_view

  alias SubjectManager.Subjects.Subject

  def mount(params, _session, socket) do
    socket =
      socket
      |> apply_action(socket.assigns.live_action, params)
      |> allow_upload(
        :image,
        accept: ~w(.png .jpeg .jpg),
        max_entries: 1,
        max_file_size: 10_000_000
      )

    {:ok, socket}
  end

  defp apply_action(socket, :new, _params) do
    subject = %Subject{}

    changeset = Subjects.change_subject(subject)

    socket
    |> assign(:page_title, "New Subject")
    |> assign(:form, to_form(changeset))
    |> assign(:subject, subject)
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    subject = Subjects.get_subject!(id)

    changeset = Subjects.change_subject(subject)

    socket
    |> assign(:page_title, "Edit Subject")
    |> assign(:form, to_form(changeset))
    |> assign(:subject, subject)
  end

  def render(assigns) do
    ~H"""
    <.header>
      {@page_title}
    </.header>
    <.simple_form for={@form} id="subject-form" phx-submit="save" phx-change="validate">
      <.input field={@form[:name]} type="text" label="Name" />
      <.input field={@form[:bio]} type="textarea" label="Bio" />

      <div class="w-32 overflow-clip mt-3">
        <.label>{@live_action == :edit && "Uploaded" || "Default" } Image</.label>
        <img src={@subject.image_path} class="mt-2" />
      </div>

      <.label>
        Change image
        (max {trunc(@uploads.image.max_file_size / 1_000_000)} MB)
      </.label>

      <div class="drop" phx-drop-target={@uploads.image.ref}>
        <.live_file_input upload={@uploads.image} />
        <span>or drag and drop here</span>
      </div>

      <div :for={entry <- @uploads.image.entries} class="flex flex-row flex-wrap justify-start items-start text-center text-slate-500 gap-2 mb-8">
        <div class="border shadow-md pb-1">
          <figure class="w-32 h-32 overflow-clip">
            <.live_img_preview entry={entry} />
          </figure>
          <.error :for={err <- upload_errors(@uploads.image, entry)}>
            {Phoenix.Naming.humanize(err)}
          </.error>
          <a
            phx-click="cancel-upload"
            phx-value-ref={entry.ref}
            class="hover:text-slate-800"
          >
            <.icon name="hero-trash" />
          </a>
        </div>
      </div>

      <.input
          field={@form[:position]}
          type="select"
          label="Position"
          prompt="Choose a position"
          options={[
            Forward: "forward",
            Midfielder: "midfielder",
            Winger: "winger",
            Defender: "defender",
            Goalkeeper: "goalkeeper"
          ]}
      />
      <.input field={@form[:team]} type="text" label="Team" />
      <:actions>
        <.button phx-disable-with="Saving...">Save Subject</.button>
      </:actions>
    </.simple_form>
    <.back navigate={~p"/admin/subjects"}>
      Back
    </.back>
    """
  end

  def handle_event("validate", %{"subject" => subject_params}, socket) do
    changeset = Subjects.change_subject(socket.assigns.subject, subject_params)
    socket = assign(socket, :form, to_form(changeset, action: :validate))

    {:noreply, socket}
  end

  def handle_event("save", %{"subject" => subject_params}, socket) do
    uploads_dir = Application.app_dir(:subject_manager, "priv/static/uploads")
    File.mkdir_p!(uploads_dir)

    uploaded_files =
      consume_uploaded_entries(socket, :image, fn %{path: path}, entry ->
        dest = Path.join(uploads_dir, "#{entry.client_name}")

        dest_new = dest <> "#{Ecto.UUID.generate()}"

        File.cp!(path, dest_new)

        {:ok, ~p"/uploads/#{Path.basename(dest_new)}"}
      end)

    subject_params =
      case uploaded_files do
        [path] ->
          Map.put(subject_params, "image_path", path <> "#{Ecto.UUID.generate}")

        _ ->
          subject_params
      end

    save_subject(socket, socket.assigns.live_action, subject_params)
  end

  def handle_event("cancel-upload", %{"ref" => ref}, socket) do
    {:noreply, cancel_upload(socket, :image, ref)}
  end

  defp save_subject(socket, :new, subject_params) do
    case Subjects.create_subject(subject_params) do
      {:ok, _subject} ->
        {
          :noreply,
          socket
          |> put_flash(:info, "Subject created successfully")
          |> push_navigate(to: ~p"/admin/subjects")
        }

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, :form, to_form(changeset))}
    end
  end

  defp save_subject(socket, :edit, subject_params) do
    case Subjects.update_subject(socket.assigns.subject, subject_params) do
      {:ok, _subject} ->
        {
          :noreply,
          socket
          |> put_flash(:info, "Subject updated successfully")
          |> push_navigate(to: ~p"/admin/subjects")
        }

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, :form, to_form(changeset))}
    end
  end
end
