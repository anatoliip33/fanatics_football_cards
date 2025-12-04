defmodule SubjectManager.SubjectsFixtures do
  @moduledoc """
  This module defines test helpers for creatinge subjects.
  """

  @doc """
  Generate a subject.
  """
  def subject_fixture(attrs \\ %{}) do
    {:ok, subject} =
      attrs
      |> Enum.into(%{
        name: "Some Name",
        position: "forward",
        team: "Dynamo Kyiv",
        bio: "Some bio that is definitely more than ten characters long."
      })
      |> SubjectManager.Subjects.create_subject()

    subject
  end
end
