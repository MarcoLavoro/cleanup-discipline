# Unity gotchas (only if the project is Unity)

Classes of defect that get documented well and fixed rarely. Look for them in the files the task touched, not in the whole repo:

- **fake null**: `GetComponent<T>() ?? AddComponent<T>()` never adds the component — the `??` operator doesn't see Unity's fake null. You need `if (x == null)`.
- **`JsonUtility` phantom object**: fields whose type is a `[Serializable]` class are **never null** after deserialization, even if absent from the JSON. This holds for every nested optional field: the null check goes on the content, not on the reference.
- **`Hide()` in `Awake`/`Start`** on the panel being toggled: initialization races with the toggle and wins at random.
- **`LogAssert.Expect`** for the error logs expected in tests, otherwise the test fails because of an error that was foreseen.

Found one of these classes → the "fix it in the same pass you discover it" rule in SKILL.md applies: a pass over all occurrences, or a tracked task.
