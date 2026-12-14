"""Check Quarto page and authoring-template front matter from the repository root."""

from pathlib import Path

import yaml


def validate():
    seen = set()
    lesson_sources = {}
    exercise_sources = []
    website = Path("website")
    pages = sorted(
        page for page in website.rglob("*.qmd")
        if all(not part.startswith(("_", ".")) for part in page.relative_to(website).parts)
    )
    pages.extend(sorted(Path("templates").glob("*.qmd")))
    if not pages:
        raise ValueError("No course pages found. Run from the repository root.")
    for page in pages:
        parts = page.read_text().split("---\n", 2)
        if len(parts) != 3 or parts[0]:
            raise ValueError(f"{page}: missing YAML front matter")
        metadata = yaml.safe_load(parts[1])
        fields = ["title"]
        section = page.parent.name
        lesson = section == "lessons" or page == Path("templates/lesson.qmd")
        exercise = section == "exercises" or page == Path("templates/exercise.qmd")
        project = section == "projects" and page.name != "index.qmd"
        if project:
            fields += ["description", "difficulty", "catalogue_order"]
        if page.name != "index.qmd" and (lesson or exercise):
            fields += ["lesson_id", "objectives", "minutes", "status"]
            if exercise:
                fields += ["exercise_id", "difficulty", "assistance_mode", "runtime"]
            else:
                fields += ["description", "prerequisites"]
        for field in fields:
            if not isinstance(metadata, dict) or field not in metadata or metadata[field] in (None, ""):
                raise ValueError(f"{page}: missing {field}")
        if "objectives" in fields:
            objectives = metadata["objectives"]
            if not isinstance(objectives, list) or not objectives or not all(
                isinstance(goal, str) and goal.strip() for goal in objectives
            ):
                raise ValueError(f"{page}: objectives must be a nonempty list of text")
        if "prerequisites" in fields:
            prerequisites = metadata["prerequisites"]
            if not isinstance(prerequisites, list) or not all(
                isinstance(lesson_id, str) and lesson_id.strip() for lesson_id in prerequisites
            ):
                raise ValueError(f"{page}: prerequisites must be a list of lesson IDs")
        if project:
            if metadata["difficulty"] not in ("Beginner", "Intermediate", "Advanced"):
                raise ValueError(f"{page}: unknown project difficulty")
            if type(metadata["catalogue_order"]) is not int or metadata["catalogue_order"] < 1:
                raise ValueError(f"{page}: catalogue_order must be a positive integer")
        if "assistance_mode" in fields and metadata["assistance_mode"] not in (
            "manual", "tutor", "collaborator", "agent"
        ):
            raise ValueError(f"{page}: unknown assistance_mode")
        if "lesson_id" in fields and page.parent.name != "templates":
            field = "exercise_id" if exercise else "lesson_id"
            key = (field, metadata[field])
            if key in seen:
                raise ValueError(f"{page}: duplicate {field} {key[1]}")
            seen.add(key)
            if exercise:
                exercise_sources.append((page, metadata["lesson_id"]))
            else:
                lesson_sources[metadata["lesson_id"]] = (page, metadata["prerequisites"])
    for page, prerequisites in lesson_sources.values():
        for prerequisite in prerequisites:
            if prerequisite not in lesson_sources or lesson_sources[prerequisite][0] >= page:
                raise ValueError(f"{page}: prerequisite {prerequisite} must name an earlier lesson")
    for page, lesson_id in exercise_sources:
        if lesson_id not in lesson_sources:
            raise ValueError(f"{page}: exercise refers to unknown lesson {lesson_id}")
    print(f"Validated {len(pages)} pages and templates.")


if __name__ == "__main__":
    validate()
