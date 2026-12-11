"
I am the command that creates a branch from a GitHub issue, named after its number and title.
"
Class {
	#name : 'IceGitHubNewBranchFromIssueCommand',
	#superclass : 'IceTipCommand',
	#category : 'Iceberg-Plugin-GitHub-Commands',
	#package : 'Iceberg-Plugin-GitHub',
	#tag : 'Commands'
}

{ #category : 'defaults' }
IceGitHubNewBranchFromIssueCommand class >> defaultName [

	^ 'Create new branch for issue...'
]

{ #category : 'accessing - defaults' }
IceGitHubNewBranchFromIssueCommand class >> defaultToolbarItemName [

	^ 'New issue'
]

{ #category : 'testing' }
IceGitHubNewBranchFromIssueCommand >> canBeExecuted [ 

	^ self repositoryModel isNotNil
]

{ #category : 'executing' }
IceGitHubNewBranchFromIssueCommand >> execute [

	(IceTipCheckoutBranchDialog on: self repositoryModel)
		withTypes: (IceGitHubPlugin new checkoutBranchPanelsOnModel: self repositoryModel);
		openDialog
]

{ #category : 'accessing' }
IceGitHubNewBranchFromIssueCommand >> iconName [

	^ #github
]

{ #category : 'testing' }
IceGitHubNewBranchFromIssueCommand >> shouldBeDisplayedOnRightSideInToolbar [

	^ true
]
