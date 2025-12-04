defmodule SubjectManager.SubjectsTest do
  use SubjectManager.DataCase

  alias SubjectManager.Subjects

  import SubjectManager.SubjectsFixtures

  @valid_attrs %{
    name: "John Doe",
    team: "Team A",
    position: "goalkeeper",
    bio: "A skilled goalkeeper"
  }

  @invalid_attrs %{name: "A", bio: "some bio", team: nil, position: nil}

  describe "list_subjects/0" do
    test "returns empty list when no subjects exist" do
      assert Subjects.list_subjects() == []
    end

    test "returns all subjects ordered by descending id" do
      subject1 = subject_fixture(%{name: "Subject One"})
      subject2 = subject_fixture(%{name: "Subject Two"})
      subject3 = subject_fixture(%{name: "Subject Three"})

      result = Subjects.list_subjects()

      assert length(result) == 3
      # Should be ordered by descending id (newest first)
      assert result |> Enum.map(& &1.id) == [subject3.id, subject2.id, subject1.id]
    end
  end

  describe "filter_subjects/1" do
    setup do
      subject1 =
        subject_fixture(%{
          name: "Alice Smith",
          team: "Team A",
          position: "forward",
          bio: "An experienced forward"
        })

      subject2 =
        subject_fixture(%{
          name: "Bob Jones",
          team: "Team B",
          position: "midfielder",
          bio: "A skilled midfielder"
        })

      subject3 =
        subject_fixture(%{
          name: "Charlie Brown",
          team: "Team A",
          position: "defender",
          bio: "A reliable defender"
        })

      {:ok, subject1: subject1, subject2: subject2, subject3: subject3}
    end

    test "filters by position", %{subject1: subject1} do
      result = Subjects.filter_subjects(%{"position" => "forward"})
      assert length(result) == 1
      assert result |> List.first() |> Map.get(:id) == subject1.id
    end

    test "filters by position with empty string returns all subjects" do
      result = Subjects.filter_subjects(%{"position" => ""})
      assert length(result) == 3
    end

    test "searches by name with partial match", %{subject1: subject1} do
      result = Subjects.filter_subjects(%{"q" => "Smith"})
      assert length(result) == 1
      assert List.first(result).id == subject1.id
    end

    test "search with empty string returns all subjects" do
      result = Subjects.filter_subjects(%{"q" => ""})
      assert length(result) == 3
    end

    test "sorts by name" do
      result = Subjects.filter_subjects(%{"sort_by" => "name"})
      names = Enum.map(result, & &1.name)
      assert names == ["Alice Smith", "Bob Jones", "Charlie Brown"]
    end

    test "sorts by team" do
      result = Subjects.filter_subjects(%{"sort_by" => "team"})
      teams = Enum.map(result, & &1.team)
      # Team A appears twice, Team B once
      assert teams == ["Team A", "Team A", "Team B"]
    end

    test "sorts by position", %{subject1: _subject1, subject2: _subject2, subject3: _subject3} do
      result = Subjects.filter_subjects(%{"sort_by" => "position"})
      # Sorted by enum value (defender < forward < midfielder)
      positions = Enum.map(result, & &1.position)
      assert positions == [:defender, :forward, :midfielder]
    end

    test "unknown sort_by falls back to id sort", %{
      subject1: subject1,
      subject2: subject2,
      subject3: subject3
    } do
      result = Subjects.filter_subjects(%{"sort_by" => ""})
      ids = Enum.map(result, & &1.id)
      # Should be sorted by id (default) in ascending order
      assert ids == [subject1.id, subject2.id, subject3.id]
    end

    test "combines filters: position + search", %{subject1: subject1} do
      result = Subjects.filter_subjects(%{"position" => "forward", "q" => "Alice"})
      assert length(result) == 1
      assert List.first(result).id == subject1.id
    end

    test "combines filters: position + search + sort", %{
      subject1: subject1,
      subject2: _subject2,
      subject3: _subject3
    } do
      result =
        Subjects.filter_subjects(%{
          "position" => "forward",
          "q" => "Smith",
          "sort_by" => "name"
        })

      assert length(result) == 1
      assert List.first(result).id == subject1.id
    end
  end

  describe "create_subject/1" do
    test "creates a subject with valid attributes" do
      {:ok, subject} = Subjects.create_subject(@valid_attrs |> Map.put(:image_path, "/images/john.jpg"))

      assert subject.name == "John Doe"
      assert subject.team == "Team A"
      assert subject.position == :goalkeeper
      assert subject.bio == "A skilled goalkeeper"
      assert subject.image_path == "/images/john.jpg"
    end

    test "uses default image_path when not provided" do
      {:ok, subject} = Subjects.create_subject(@valid_attrs)

      assert subject.image_path == "/images/placeholder.jpg"
    end

    test "fails with invalid attributes" do
      assert {:error, %Ecto.Changeset{} = changeset} = Subjects.create_subject(@invalid_attrs)

      assert not changeset.valid?
      errors = errors_on(changeset)
      assert "should be at least 3 character(s)" in errors.name
      assert "should be at least 10 character(s)" in errors.bio
      assert "can't be blank" in errors.team
      assert "can't be blank" in errors.position
    end
  end

  describe "update_subject/2" do
    test "updates a subject with valid attributes" do
      subject = subject_fixture()
      update_attrs = %{name: "Updated", bio: "Updated bio content"}

      {:ok, updated} = Subjects.update_subject(subject, update_attrs)

      assert updated.name == "Updated"
      assert updated.bio == "Updated bio content"
      assert updated.id == subject.id
    end

    test "fails with invalid attributes" do
      subject = subject_fixture()

      assert {:error, %Ecto.Changeset{}} = Subjects.update_subject(subject, @invalid_attrs)
    end
  end

  describe "delete_subject/1" do
    test "deletes a subject" do
      subject = subject_fixture()

      {:ok, deleted} = Subjects.delete_subject(subject)

      assert deleted.id == subject.id
      assert_raise Ecto.NoResultsError, fn -> Subjects.get_subject!(subject.id) end
    end
  end
end
