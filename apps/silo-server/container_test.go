package main

import (
	"testing"

	helpers "github.com/home-operations/containers/tests"
)

func Test(t *testing.T) {
	image := helpers.GetTestImage("ghcr.io/home-operations/silo-server:rolling")

	// The server doesn't open its port without a database, so run a command that needs none
	helpers.RequireCommandSucceeds(t, image, nil, "/usr/local/bin/silo", "node-key", "generate", "--id", "1")

	helpers.RequireCommandSucceeds(t, image, nil, "ffmpeg", "-version")
	helpers.RequireCommandSucceeds(t, image, nil, "ffprobe", "-version")
	helpers.RequireCommandSucceeds(t, image, nil, "git", "--version")
	helpers.RequireCommandSucceeds(t, image, nil, "npm", "--version")
	helpers.RequireCommandSucceeds(t, image, nil, "tesseract", "--version")
}
