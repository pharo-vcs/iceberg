"Clone over HTTPS: the CI has no SSH key, and the Iceberg of the image does not match an HTTPS clone with the SSH URL of the same repository"
Iceberg remoteTypeSelector: #httpsUrl.

"Unload only the baselines, so Metacello reloads the packages from the repository"
#(
	'BaselineOfLibGit'
	'BaselineOfIceberg'
)
do: [ :each |
    (each asPackageIfAbsent: [
        (each , ' not found') traceCr.
        nil ])
            ifNotNil: [ :package |
                ('Removing ', each) traceCr.
                package removeFromSystem ] ]
