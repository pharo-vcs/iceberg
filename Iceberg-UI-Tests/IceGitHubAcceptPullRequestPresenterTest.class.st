Class {
	#name : 'IceGitHubAcceptPullRequestPresenterTest',
	#superclass : 'TestCase',
	#category : 'Iceberg-UI-Tests-Dialogs',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Dialogs'
}

{ #category : 'tests' }
IceGitHubAcceptPullRequestPresenterTest >> testCommentGrowsWithTheWindow [

	| presenter window height |
	presenter := IceGitHubAcceptPullRequestPresenter new.
	window := presenter open.
	[
	window resize: 600 @ 300.
	window adapter widget fullBounds.
	height := presenter messageText adapter widget height.
	window resize: 600 @ 500.
	window adapter widget fullBounds.
	self assert: presenter messageText adapter widget height equals: height + 200 ] ensure: [ window close ]
]
