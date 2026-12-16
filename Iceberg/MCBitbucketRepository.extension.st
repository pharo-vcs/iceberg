Extension { #name : 'MCBitbucketRepository' }

{ #category : '*Iceberg-Adapters' }
MCBitbucketRepository >> httpsUrl [
	^ 'https://bitbucket.org/', projectPath, '.git'
]

{ #category : '*Iceberg-Adapters' }
MCBitbucketRepository >> scpUrl [
	"Since 2026-11-12 Bitbucket Cloud accepts SSH connections only on ssh.bitbucket.org. HTTPS stays on bitbucket.org."

	^ 'git@ssh.bitbucket.org:', projectPath, '.git'
]
