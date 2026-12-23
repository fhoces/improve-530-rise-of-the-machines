#!/bin/bash
# Calls GNU Octave. Set OCTAVE to your own command, for example OCTAVE="octave-cli --norc".
exec ${OCTAVE:-octave-cli --norc} "$@"
