"
I check that the GitHub plugin reads the JSON answered by the GitHub REST API, without the network.
The JSON is parsed with STON, as `IceGitHubAPI` does: its keys are Strings.
"
Class {
	#name : 'IceGitHubJSONTest',
	#superclass : 'TestCase',
	#category : 'Iceberg-UI-Tests-GitHub',
	#package : 'Iceberg-UI-Tests',
	#tag : 'GitHub'
}

{ #category : 'accessing' }
IceGitHubJSONTest >> pullRequestJSON [

	^ STON fromString: '{"number":42,"state":"open","title":"Fix the thing","body":"Fixes #41",
"url":"https://api.github.com/repos/pharo-vcs/iceberg/pulls/42","html_url":"https://github.com/pharo-vcs/iceberg/pull/42",
"user":{"login":"octocat"},
"head":{"label":"octocat:fix-41","ref":"fix-41","sha":"1111111111111111111111111111111111111111","repo":{"ssh_url":"git@github.com:octocat/iceberg.git"}},
"base":{"label":"pharo-vcs:Pharo15","ref":"Pharo15","sha":"2222222222222222222222222222222222222222","repo":{"name":"iceberg","owner":{"login":"pharo-vcs"}}}}'
]

{ #category : 'tests' }
IceGitHubJSONTest >> testErrorReadsItsMessages [

	| error |
	error := IceGitHubError for: ((ZnResponse statusCode: 422)
			          entity: (ZnEntity json: '{"message":"Validation Failed","errors":[{"code":"custom","message":"No commits"},{"code":"invalid","field":"head"}]}');
			          yourself).

	self assert: error messageText equals: 'Validation Failed'.
	self assert: error messageBody equals: 'No commits' , String cr , 'Invalid field: head'
]

{ #category : 'tests' }
IceGitHubJSONTest >> testProtocolsGiveTheKeyOfTheirUrlInARepository [

	| repository |
	repository := STON fromString: '{"clone_url":"https://github.com/pharo-vcs/iceberg.git","ssh_url":"git@github.com:pharo-vcs/iceberg.git"}'.

	self assert: (repository at: IceHttpsProtocol githubRequestUrlKey) equals: 'https://github.com/pharo-vcs/iceberg.git'.
	self assert: (repository at: IceSSHProtocol githubRequestUrlKey) equals: 'git@github.com:pharo-vcs/iceberg.git'
]

{ #category : 'tests' }
IceGitHubJSONTest >> testPullRequestReadsItsJSON [

	| pullRequest |
	pullRequest := IceGitHubPullRequest fromJSON: self pullRequestJSON.

	self assert: pullRequest number equals: 42.
	self assert: pullRequest state equals: 'open'.
	self assert: pullRequest title equals: 'Fix the thing'.
	self assert: pullRequest body equals: 'Fixes #41'.
	self assert: pullRequest author equals: 'octocat'.
	self assert: pullRequest url equals: 'https://api.github.com/repos/pharo-vcs/iceberg/pulls/42'.
	self assert: pullRequest htmlUrl equals: 'https://github.com/pharo-vcs/iceberg/pull/42'.
	self assert: pullRequest headLabel equals: 'octocat:fix-41'.
	self assert: pullRequest headRef equals: 'fix-41'.
	self assert: pullRequest headSHA equals: '1111111111111111111111111111111111111111'.
	self assert: pullRequest baseLabel equals: 'pharo-vcs:Pharo15'.
	self assert: pullRequest baseSHA equals: '2222222222222222222222222222222222222222'.
	self assert: pullRequest owner equals: 'pharo-vcs'.
	self assert: pullRequest projectName equals: 'iceberg'
]
