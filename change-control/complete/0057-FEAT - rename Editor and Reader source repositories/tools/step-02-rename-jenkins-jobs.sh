#!/usr/bin/env bash
set -euo pipefail
# Run on pluto from outside any directory being renamed. Default read-only.
[[ $# -eq 0 || ( $# -eq 1 && "$1" == '--apply' ) ]] || { echo 'usage: step-02-rename-jenkins-jobs.sh [--apply]' >&2; exit 2; }
mode="${1:-dry-run}"
host='admin-at-jenkins-at-pluto'
ssh -o BatchMode=yes "$host" groovy = <<GROOVY
import jenkins.model.Jenkins

def j = Jenkins.get()
def pairs = [['diaries-client-pipeline','diaries-editor-pipeline'],
             ['diaries-web-pipeline','diaries-reader-pipeline']]
def details = pairs.collect { oldName, newName ->
    def oldJob = j.getItemByFullName(oldName)
    def newJob = j.getItemByFullName(newName)
    if (oldJob == null || newJob != null) throw new IllegalStateException("Expected old job present and target absent: \${oldName} -> \${newName}")
    def busyBranches = oldJob.items.findAll { branch -> branch.builds.any { it.isBuilding() } }
    def indexing = oldJob.getIndexing()
    def indexingActive = indexing != null && indexing.isBuilding()
    def queued = j.queue.items.findAll { item ->
        def taskName = item.task.fullName
        taskName == oldName || taskName.startsWith(oldName + '/')
    }
    if (busyBranches || indexingActive || queued) {
        throw new IllegalStateException("Job is not idle: \${oldName} (running=\${busyBranches.size()}, indexing=\${indexingActive}, queued=\${queued.size()})")
    }
    def branchNext = oldJob.items.collectEntries { branch -> [(branch.name): branch.nextBuildNumber] }
    def count = oldJob.items.sum { it.builds.size() } ?: 0
    if (count <= 0) throw new IllegalStateException("No build history for \${oldName}; stopping")
    println "BEFORE \${oldName}: branches=\${oldJob.items.size()} builds=\${count}"
    [oldJob, newName, count, branchNext]
}
if ('${mode}' == '--apply') {
    details.each { oldJob, newName, count, branchNext ->
        oldJob.renameTo(newName)
        def renamed = j.getItemByFullName(newName)
        def after = renamed.items.sum { it.builds.size() } ?: 0
        if (after != count) throw new IllegalStateException("Build count changed after rename: \${newName} \${count} -> \${after}")
        def afterNext = renamed.items.collectEntries { branch -> [(branch.name): branch.nextBuildNumber] }
        if (afterNext != branchNext) throw new IllegalStateException("nextBuildNumber changed after rename: \${newName} \${branchNext} -> \${afterNext}")
        println "PASS RENAMED \${newName}: builds=\${after} nextBuildNumbers=\${afterNext}"
    }
} else {
    println 'DRY RUN ONLY: add --apply to rename jobs'
}
GROOVY
