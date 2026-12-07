Help me investigate a flaky test in the current workshop application. I will point you to the test and its log from a local or test environment; do not assume the test is flaky until we have repeatable observations. Read the test file, the fixtures and only the code that affects its outcome. Do not read secrets.

Record the exact command, commit, inputs, number of runs and number of failures. With my approval, repeat the test a limited number of times, e.g. 10, with the same data. If the failure cannot be reproduced, state the limitations and hypotheses to check next. No failures do not prove stability.

Evaluate timing, ordering, asynchrony, shared state and external dependencies. Tie every hypothesis to the log or the code. Propose one experiment that discriminates between causes. Do not mask the problem with an arbitrary sleep, a larger timeout, a retry, a skip or a weaker assertion.

After the cause is confirmed, propose a minimal fix and a regression test. Keep fixing the test separate from fixing the application. Before and after the change, compare the same limited run. Return evidence, the remaining uncertainty and the diff; do not declare it fixed on a single green run alone.
