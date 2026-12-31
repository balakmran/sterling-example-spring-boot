# Sterling example: Spring Boot 4

A small Spring Boot 4 service built with [Sterling](https://github.com/balakmran/sterling),
the code-quality gate for Java 21+ Gradle builds. It shows what Sterling takes to set
up on a service that looks like yours, and what it catches.

- Java 25, Spring Boot 4.1, Gradle 9
- Lombok (`@Value`, `@Builder`) and a MapStruct mapper
- an API interface generated from an OpenAPI spec into `build/generated`
- a `test` suite and an `integrationTest` JVM test suite with `@SpringBootTest`

It has no database, so it needs only a JDK 25.

## Run the gate

```bash
./gradlew build                          # the gate, at STANDARD
./gradlew build -Psterling.profile=strict
./gradlew stlFix                         # apply Error Prone's fixes, then format
./gradlew stlInfo                        # what Sterling resolved
```

```
Sterling 0.14.0
Project:              sterling-example-spring-boot
Profile:              STANDARD
Gate wired to check:  yes
Daemon JVM:           25
Java toolchain:       25
Formatting:           on   (google-java-format 2.0.0 via Spotless 8.12.0)
Error Prone:          on   (2.54.0; warnings are not errors)
NullAway:             on   (0.14.4; JSpecify 1.0.1; @NullMarked code only; explicit null marking required; 3 of 3 main packages @NullMarked)
SpotBugs:             on   (4.10.5; effort default; medium confidence and up)
Coverage:             on   (JaCoCo 0.8.16; instruction >= 90%, branch >= 70%; integrationTest, test; Spring Boot main class excluded)
```

## See it catch something

Each patch in [`demos/`](demos) breaks the code in one way. `demos/run.sh` applies
it, runs the task that catches it, prints the finding and puts the code back:

```bash
demos/run.sh             # all of them
demos/run.sh nullaway    # just one
```

| Demo | What it breaks | Caught by |
|---|---|---|
| `formatting` | Spacing that google-java-format wouldn't produce | `stlFmtCheck` |
| `error-prone` | An exception that is created but never thrown | `stlLint` |
| `nullaway` | A method that can return null but doesn't say so | `stlLint` |
| `null-marking` | A new package that isn't `@NullMarked` | `stlLint` |
| `spotbugs` | A failed file delete that nobody notices | `stlBugs` |
| `coverage` | A new method without a test | `stlCov` |

Every run also writes what the gate found to `build/sterling/findings.json`, one
entry per finding with its tool, rule, file and line, for scripts and coding agents.

CI runs them too, so they keep working.

## Where each part is set up

| Part | Where |
|---|---|
| The plugin, and this service's own settings: null marking required, coverage of at least 90% | [`build.gradle.kts`](build.gradle.kts) |
| The profile: `lenient`, `standard` or `strict` | [`gradle.properties`](gradle.properties) |
| Null checking, one package at a time | `@NullMarked` in each `package-info.java` |
| Formatting before each commit, the whole gate before each push | [`.pre-commit-config.yaml`](.pre-commit-config.yaml) |
| The gate under `STANDARD` and `STRICT`, with findings shown on the pull request | [`ci.yml`](.github/workflows/ci.yml), [problem matcher](.github/sterling-problem-matcher.json) |
| Pull requests held to their own changes: formatting of changed files, and Error Prone, NullAway, SpotBugs and coverage on changed code | [`ratchet.init.gradle`](.github/ratchet.init.gradle) |

Everything else is Sterling's default. It leaves the generated classes and the
application class out of coverage, counts the integration suite, and formats
nothing under `build/generated`, with no configuration here.

The changed-code check is for teams adopting Sterling on code that already has findings,
without a reformat commit or a baseline: old findings are reported but don't fail it.
This service doesn't need it, so it's set from an init script in CI and not in the
build script.

## With a coding agent

Sterling has an [agent plugin](https://balakmran.github.io/sterling/agents/) with
skills to adopt Sterling, fix its findings, mark packages `@NullMarked` and upgrade.

Licensed under the [Apache License 2.0](LICENSE).
