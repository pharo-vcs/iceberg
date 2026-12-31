"
I am the action that creates a pull request, without any request to GitHub: I open an `IceGitHubCreatePullRequestPresenterMock`.
"
Class {
	#name : 'IceGitHubNewPullRequestActionMock',
	#superclass : 'IceGitHubNewPullRequestAction',
	#instVars : [
		'isTokenValid'
	],
	#category : 'Iceberg-UI-Tests-Dialogs',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Dialogs'
}

{ #category : 'private' }
IceGitHubNewPullRequestActionMock >> checkCredentials [
	"The real answer of GitHub needs the network."

	self github handleUnauthorized: (isTokenValid
		 ifTrue: [ ZnResponse ok: (ZnEntity text: '{}') ]
		 ifFalse: [ ZnResponse unauthorized: 'Basic' ])
]

{ #category : 'initialization' }
IceGitHubNewPullRequestActionMock >> initialize [

	super initialize.
	isTokenValid := false
]

{ #category : 'accessing' }
IceGitHubNewPullRequestActionMock >> isTokenValid: aBoolean [

	isTokenValid := aBoolean
]

{ #category : 'private' }
IceGitHubNewPullRequestActionMock >> newPresenter [

	^ IceGitHubCreatePullRequestPresenterMock
		  newApplication: self application
		  repository: self repository
		  credentials: self credentials
		  headRemote: remote
]
