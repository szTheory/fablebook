defmodule OperatorHost.SubjectMatrix.Subjects.Primitive do
  use Phoenix.Component

  attr(:label, :string, default: "Primitive")
  def render(assigns), do: ~H"<span>{@label}</span>"
end

defmodule OperatorHost.SubjectMatrix.Subjects.Pattern do
  use Phoenix.Component

  attr(:label, :string, default: "Pattern")
  def render(assigns), do: ~H"<span>{@label}</span>"
end

defmodule OperatorHost.SubjectMatrix.Subjects.Area do
  use Phoenix.Component

  attr(:label, :string, default: "Area")
  def render(assigns), do: ~H"<span>{@label}</span>"
end

defmodule OperatorHost.SubjectMatrix.Subjects.Screen do
  use Phoenix.Component

  attr(:label, :string, default: "Screen")
  def render(assigns), do: ~H"<span>{@label}</span>"
end

defmodule OperatorHost.SubjectMatrix.Subjects.PrimitiveLiveComponent do
  def __live__, do: %{kind: :component}
end

defmodule OperatorHost.SubjectMatrix.Subjects.PatternLiveComponent do
  def __live__, do: %{kind: :component}
end

defmodule OperatorHost.SubjectMatrix.Subjects.AreaLiveComponent do
  def __live__, do: %{kind: :component}
end

defmodule OperatorHost.SubjectMatrix.Subjects.PrimitiveLiveView do
  def __live__, do: %{kind: :view}
end

defmodule OperatorHost.SubjectMatrix.Subjects.PatternLiveView do
  def __live__, do: %{kind: :view}
end

defmodule OperatorHost.SubjectMatrix.Subjects.AreaLiveView do
  def __live__, do: %{kind: :view}
end

defmodule OperatorHost.SubjectMatrix.Subjects.ScreenLiveView do
  def __live__, do: %{kind: :view}
end

defmodule OperatorHost.SubjectMatrix.Subjects.RenamedLiveKind do
  def __live__, do: %{kind: :renamed_component}
end

defmodule OperatorHost.SubjectMatrix.Subjects.Unmarked do
  def render(assigns), do: assigns
end

defmodule OperatorHost.SubjectMatrix.Book do
  def __fablebook_book__ do
    %{
      id: "subject_matrix",
      title: "Subject matrix fixtures",
      description: "Compile-time fixtures for permitted Story subject kinds.",
      path: "/admin/dev/fablebook",
      otp_app: :operator_host,
      namespace: __MODULE__,
      story_modules: :discover
    }
  end
end

defmodule OperatorHost.SubjectMatrix.Book.Primitive do
  use Fablebook.Story,
    subject: &OperatorHost.SubjectMatrix.Subjects.Primitive.render/1,
    tier: :primitive

  @scenario desc: "A presentational function component at Primitive tier."
  def show, do: %{attrs: %{label: "Primitive"}}
end

defmodule OperatorHost.SubjectMatrix.Book.Pattern do
  use Fablebook.Story,
    subject: &OperatorHost.SubjectMatrix.Subjects.Pattern.render/1,
    tier: :pattern

  @scenario desc: "A presentational function component at Pattern tier."
  def show, do: %{attrs: %{label: "Pattern"}}
end

defmodule OperatorHost.SubjectMatrix.Book.Area do
  use Fablebook.Story,
    subject: &OperatorHost.SubjectMatrix.Subjects.Area.render/1,
    tier: :area

  @scenario desc: "A presentational function component at Area tier.",
            persona: "operator",
            job: "JOB-SUBJECT-MATRIX"
  def show, do: %{attrs: %{label: "Area"}}
end

defmodule OperatorHost.SubjectMatrix.Book.Screen do
  use Fablebook.Story,
    subject: &OperatorHost.SubjectMatrix.Subjects.Screen.render/1,
    tier: :screen

  @scenario desc: "A presentational function component at Screen tier.",
            persona: "operator",
            job: "JOB-SUBJECT-MATRIX"
  def show, do: %{attrs: %{label: "Screen"}}
end

defmodule OperatorHost.SubjectMatrix.Book.PrimitiveLiveComponent do
  use Fablebook.Story,
    subject: OperatorHost.SubjectMatrix.Subjects.PrimitiveLiveComponent,
    tier: :primitive,
    controls: %{label: %{type: :text}}

  @scenario desc: "A Primitive LiveComponent with declared controls."
  def show, do: %{attrs: %{label: "Controlled"}}
end

defmodule OperatorHost.SubjectMatrix.Book.PatternLiveComponent do
  use Fablebook.Story,
    subject: OperatorHost.SubjectMatrix.Subjects.PatternLiveComponent,
    tier: :pattern,
    controls: %{label: %{type: :text}}

  @scenario desc: "A Pattern LiveComponent with declared controls."
  def show, do: %{attrs: %{label: "Controlled"}}
end

defmodule OperatorHost.SubjectMatrix.Book.AreaLiveComponent do
  use Fablebook.Story,
    subject: OperatorHost.SubjectMatrix.Subjects.AreaLiveComponent,
    tier: :area,
    controls: %{label: %{type: :text}}

  @scenario desc: "An Area LiveComponent with declared controls.",
            persona: "operator",
            job: "JOB-SUBJECT-MATRIX"
  def show, do: %{attrs: %{label: "Controlled"}}
end

defmodule OperatorHost.SubjectMatrix.Book.PrimitiveLiveView do
  use Fablebook.Story,
    subject: OperatorHost.SubjectMatrix.Subjects.PrimitiveLiveView,
    tier: :primitive,
    waiver: %{reason: "This fixture records a Story-scoped LiveView exception."}

  @scenario desc: "A Primitive LiveView with a reasoned waiver."
  def show, do: %{attrs: %{}}
end

defmodule OperatorHost.SubjectMatrix.Book.PatternLiveView do
  use Fablebook.Story,
    subject: OperatorHost.SubjectMatrix.Subjects.PatternLiveView,
    tier: :pattern,
    waiver: %{reason: "This fixture records a Story-scoped LiveView exception."}

  @scenario desc: "A Pattern LiveView with a reasoned waiver."
  def show, do: %{attrs: %{}}
end

defmodule OperatorHost.SubjectMatrix.Book.AreaLiveView do
  use Fablebook.Story,
    subject: OperatorHost.SubjectMatrix.Subjects.AreaLiveView,
    tier: :area,
    waiver: %{reason: "This fixture records a Story-scoped LiveView exception."}

  @scenario desc: "An Area LiveView with a reasoned waiver.",
            persona: "operator",
            job: "JOB-SUBJECT-MATRIX"
  def show, do: %{attrs: %{}}
end

defmodule OperatorHost.SubjectMatrix.Book.ScreenLiveView do
  use Fablebook.Story,
    subject: OperatorHost.SubjectMatrix.Subjects.ScreenLiveView,
    tier: :screen,
    waiver: %{reason: "This fixture records a Story-scoped LiveView exception."}

  @scenario desc: "A Screen LiveView with a reasoned waiver.",
            persona: "operator",
            job: "JOB-SUBJECT-MATRIX"
  def show, do: %{attrs: %{}}
end
