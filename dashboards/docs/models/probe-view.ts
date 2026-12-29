export const title = "One run of a session probe";
export const state = (v: any) => {
  switch (v.pc) {
    case "sweep": return "Run starts";
    case "create": return "Leftovers deleted";
    case "wait": return "Session queued or running";
    case "read": return "Reading the session log";
    case "delete": return "Deleting the session";
    case "push": return "Pushing the result";
    case "done": return v.pushed === "ok" ? "Reported success"
      : v.pushed === "failed" ? "Reported failure" : "Nothing reported";
  }
};
export const group = (v: any) =>
  ["sweep", "create", "wait", "read"].includes(v.pc) ? "Probing"
  : ["delete", "push"].includes(v.pc) ? "Cleaning up and reporting" : "Run over";
export const colors = { Probing: "blue", "Cleaning up and reporting": "orange", "Run over": "purple" };
export const step = (action: string) => ({
  Sweep: "the probe deletes sessions earlier runs left",
  Created: "Skaha accepts the session",
  Refused: "Skaha refuses the session",
  Completes: "the session completes",
  SessionFails: "the session fails",
  Deadline: "the timeout passes",
  LogSaysOk: "the probe reads the log",
  LogSaysFail: "the probe reads the log",
  Deleted: "the probe deletes the session",
  DeleteMissed: "the probe deletes the session",
  PodKilled: "the probe pod is killed",
  PushOk: "Prometheus accepts the push",
  PushRejected: "Prometheus rejects the push",
  NextRun: "the CronJob fires again",
} as Record<string, string>)[action] ?? action;
