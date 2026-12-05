"
I test `IceGitHubNewBranchFromIssuePanel`, the panel that creates a branch named after a GitHub issue.
I check that it keeps working when its remote list is refreshed after a remote is added from the panel.
"
Class {
	#name : 'IceGitHubNewBranchFromIssuePanelTest',
	#superclass : 'IceAbstractTestCase',
	#category : 'Iceberg-UI-Tests-Browsers',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Browsers'
}

{ #category : 'running' }
IceGitHubNewBranchFromIssuePanelTest >> newFixture [

	^ IceSinglePackageFixture inGit
]

{ #category : 'tests' }
IceGitHubNewBranchFromIssuePanelTest >> testRefreshingRemotesAfterAddingOneSelectsIt [
	"Adding a remote from the panel refreshes the remote list, which first clears its selection."

	| panel |
	self repository addRemote: (IceGitRemote name: 'origin' url: 'https://github.com/owner/name.git').
	panel := IceGitHubNewBranchFromIssuePanel on: (IceTipRepositoryModel on: self repository).
	self repository addRemote: (IceGitRemote name: 'fork' url: 'https://github.com/fork/name.git').

	panel remotePanel model reset.
	panel remotePanel
		refresh;
		selectRemoteNamed: 'fork'.

	self assert: panel selectRemoteModel remote name equals: 'fork'
]
