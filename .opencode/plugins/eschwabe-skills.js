// OpenCode 2 plugin: registers every skill in skills/. No dependencies.
import { readdirSync, readFileSync } from "node:fs"
import { join } from "node:path"
import { fileURLToPath } from "node:url"

const root = fileURLToPath(new URL("../../skills", import.meta.url))

// Reads the one-line `key: value` fields that SKILL.md headers here use.
// scripts/check.sh checks the result against a real YAML parser.
function readSkill(id) {
  const path = join(root, id, "SKILL.md")
  const match = readFileSync(path, "utf8").match(/^---\r?\n([\s\S]*?)\r?\n---\r?\n([\s\S]*)$/)
  if (!match) throw new Error("SKILL.md has no valid header")
  const [, header, content] = match
  const field = (key) => {
    const value = header.match(new RegExp(`^${key}:[ \\t]*(.*?)[ \\t]*$`, "m"))?.[1]
    return value?.startsWith('"') ? JSON.parse(value) : value
  }
  return {
    id,
    name: field("name"),
    description: field("description"),
    autoinvoke: field("disable-model-invocation") !== "true",
    path,
    content,
  }
}

// Skips a folder it can't read, such as one left behind by a deleted skill, so the rest still load.
export function readSkills() {
  return readdirSync(root, { withFileTypes: true })
    .filter((entry) => entry.isDirectory())
    .flatMap((entry) => {
      try {
        return [readSkill(entry.name)]
      } catch (error) {
        console.warn(`[eschwabe-skills] skipped ${entry.name}: ${error.message}`)
        return []
      }
    })
}

export default {
  id: "eschwabe-skills",

  async setup(ctx) {
    const skills = readSkills()
    await ctx.skill.transform((editor) => {
      // A skill the user or project already has under the same name wins.
      const taken = skills.filter((skill) => editor.get(skill.id))
      if (taken.length) {
        console.warn(`[eschwabe-skills] kept your own copy of: ${taken.map((skill) => skill.id).join(", ")}`)
      }
      for (const skill of skills) if (!taken.includes(skill)) editor.add(skill)
    })
  },
}
