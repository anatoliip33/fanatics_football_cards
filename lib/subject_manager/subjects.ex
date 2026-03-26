defmodule SubjectManager.Subjects do
  @moduledoc """
  Context for managing `Subject` records.
  """

  alias SubjectManager.Subjects.Subject
  alias SubjectManager.Repo

  import Ecto.Query

  def subscribe() do
    Phoenix.PubSub.subscribe(SubjectManager.PubSub, "subject:all")
  end

  def broadcast(message) do
    Phoenix.PubSub.broadcast(SubjectManager.PubSub, "subject:all", message)
  end

  def list_subjects() do
    Subject
    |> order_by(desc: :id)
    |> Repo.all()
  end

  @doc """
  Retrieve all `Subject` records that match the given filter `params`.

  ## Examples

      iex> filter_subjects(%{"position" => "Professor", "q" => "bio"})
      [%Subject{...}, ...]
  """
  def filter_subjects(params, offset) do
    Subject
    |> with_position(params["position"])
    |> search_by(params["q"])
    |> sort(params["sort_by"])
    |> offset(^offset)
    |> limit(3)
    |> Repo.all()
  end

  def subjects_count(params) do
    Subject
    |> with_position(params["position"])
    |> search_by(params["q"])
    |> Repo.aggregate(:count, :id)
  end

  def create_subject(attrs \\ %{}) do
    %Subject{}
    |> Subject.changeset(attrs)
    |> Repo.insert()
    |> case do
      {:ok, subject} ->
        broadcast({:subject_created, subject})
        {:ok, subject}

      error ->
        error
    end
  end

  def change_subject(%Subject{} = subject, attrs \\ %{}) do
    Subject.changeset(subject, attrs)
  end

  def update_subject(%Subject{} = subject, attrs) do
    subject
    |> Subject.changeset(attrs)
    |> Repo.update()
    |> case do
      {:ok, subject} ->
        broadcast({:subject_updated, subject})
        {:ok, subject}

      error ->
        error
    end
  end

  def get_subject!(id) do
    Repo.get!(Subject, id)
  end

  def delete_subject(%Subject{} = subject) do
    Repo.delete(subject)
    |> case do
      {:ok, subject} ->
        broadcast({:subject_deleted, subject})
        {:ok, subject}

      error ->
        error
    end
  end

  defp with_position(query, position) when position in ["", nil], do: query

  defp with_position(query, position) do
    where(query, position: ^position)
  end

  defp search_by(query, q) when q in ["", nil], do: query

  defp search_by(query, q) do
    where(query, [s], like(s.name, ^"%#{q}%"))
  end

  defp sort(query, "name") do
    order_by(query, :name)
  end

  defp sort(query, "team") do
    order_by(query, :team)
  end

  defp sort(query, "position") do
    order_by(query, :position)
  end

  defp sort(query, _) do
    order_by(query, :id)
  end
end
