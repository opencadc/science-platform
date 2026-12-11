const names: Record<string, string> = {
  queued: "Queued in Kueue",
  pending: "Pod starting",
  running: "Running",
  succeeded: "Finished",
  failed: "Failed",
  gone: "Deleted",
};
export const title = "A session as the dashboards see it";
export const state = (v: any) => names[v.stage];
export const group = (v: any) =>
  v.stage === "queued" || v.stage === "pending" ? "Waiting"
  : v.stage === "running" ? "Using resources"
  : "Ended";
export const colors = { Waiting: "yellow", "Using resources": "teal", Ended: "purple" };
export const step = (action: string) => ({
  KueueAdmits: "Kueue admits the Job",
  PodStarts: "the container starts",
  ExitsZero: "the container exits 0",
  ExitsNonZero: "the container exits non-zero or is OOM-killed",
  OOMKilled: "the container exits non-zero or is OOM-killed",
  UserDeletes: "the user deletes the session",
  TTLDeletes: "the Job TTL removes it",
  Evaluate: null,
} as Record<string, string | null>)[action] ?? action;
