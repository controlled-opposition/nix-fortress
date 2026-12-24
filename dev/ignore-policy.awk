function fail(message) {
  print FILENAME ":" FNR ": " message > "/dev/stderr"
  failed = 1
}

FNR == 1 { reason = 0 }

/nib: *ignore|deadnix: *skip/ { fail("nib ignores are not allowed; fix the code") }

/ast-grep-ignore/ && !/^ *# ast-grep-ignore: [a-z-]+(, [a-z-]+)*$/ {
  fail("put `# ast-grep-ignore: <rule>` alone on the line above the code")
}

/ast-grep-ignore/ && !reason { fail("explain the ignore in a comment on the line above it") }

{ reason = /^ *# *[^ ]/ && !/ast-grep-ignore/ }

END { exit failed }
