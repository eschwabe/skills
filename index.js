// OpenCode plugin: registers every skill in skills/.
// OpenCode 1 calls server() and OpenCode 2 calls setup(). No dependencies.
import { readdirSync, readFileSync } from "node:fs"
import { join } from "node:path"
import { fileURLToPath } from "node:url"

const root = fileURLToPath(new URL("./skills", import.meta.url))

// Reads the one-line `key: value` fields that SKILL.md headers here use.
// scripts/check.sh checks the result against a real YAML parser.
export function readSkills() {
  return readdirSync(root, { withFileTypes: true })
    .filter((entry) => entry.isDirectory())
    .map((entry) => {
      const path = join(root, entry.name, "SKILL.md")
      const [, header, content] = readFileSync(path, "utf8").match(/^---\r?\n([\s\S]*?)\r?\n---\r?\n([\s\S]*)$/)
      const field = (key) => {
        const value = header.match(new RegExp(`^${key}:[ \\t]*(.*?)[ \\t]*$`, "m"))?.[1]
        return value?.startsWith('"') ? JSON.parse(value) : value
      }
      return {
        id: entry.name,
        name: field("name"),
        description: field("description"),
        autoinvoke: field("disable-model-invocation") !== "true",
        path,
        content,
      }
    })
}

export default {
  id: "eschwabe-skills",

  async server() {
    return {
      async config(config) {
        config.skills ??= {}
        config.skills.paths = [...(config.skills.paths ?? []), root]
      },
    }
  },

  async setup(ctx) {
    const skills = readSkills()
    await ctx.skill.transform((editor) => {
      for (const skill of skills) editor.add(skill)
    })
  },
}
