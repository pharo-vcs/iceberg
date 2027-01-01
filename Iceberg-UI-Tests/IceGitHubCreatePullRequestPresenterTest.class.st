Class {
	#name : 'IceGitHubCreatePullRequestPresenterTest',
	#superclass : 'IceAbstractTestCase',
	#category : 'Iceberg-UI-Tests-Dialogs',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Dialogs'
}

{ #category : 'running' }
IceGitHubCreatePullRequestPresenterTest >> newFixture [

	^ IceSinglePackageFixture inGit
]

{ #category : 'private' }
IceGitHubCreatePullRequestPresenterTest >> newPresenterWithPassword: aString [

	self repository addRemote: (IceGitRemote name: 'origin' url: 'git@github.com:owner/name.git').
	^ IceGitHubCreatePullRequestPresenterMock
		  newApplication: SpApplication new
		  repository: self repository
		  credentials: (IcePlaintextCredentials new
			   username: 'someone';
			   password: aString;
			   yourself)
		  headRemote: self repository origin
]

{ #category : 'tests' }
IceGitHubCreatePullRequestPresenterTest >> testCommentGrowsWithTheWindow [

	| presenter window height |
	self repository addRemote: (IceGitRemote name: 'origin' url: 'git@github.com:owner/name.git').
	presenter := IceGitHubCreatePullRequestPresenterMock
		             newApplication: SpApplication new
		             repository: self repository
		             credentials: nil
		             headRemote: self repository origin.
	window := presenter open.
	[
	window resize: 700 @ 400.
	window adapter widget fullBounds.
	height := presenter bodyPanel adapter widget height.
	window resize: 700 @ 600.
	window adapter widget fullBounds.
	self assert: presenter bodyPanel adapter widget height equals: height + 200 ] ensure: [ window close ]
]

{ #category : 'tests' }
IceGitHubCreatePullRequestPresenterTest >> testIsAuthenticated [

	self assert: (self newPresenterWithPassword: 'valid token') isAuthenticated
]

{ #category : 'tests' }
IceGitHubCreatePullRequestPresenterTest >> testIsNotAuthenticatedWithRefusedCredentials [

	self deny: (self newPresenterWithPassword: 'account password') isAuthenticated
]
