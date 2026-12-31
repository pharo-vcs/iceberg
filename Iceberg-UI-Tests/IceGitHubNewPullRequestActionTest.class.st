"
I check what `IceGitHubNewPullRequestAction` does when GitHub refuses the stored credentials. The credentials are made up and no test uses the network.
"
Class {
	#name : 'IceGitHubNewPullRequestActionTest',
	#superclass : 'IceAbstractTestCase',
	#instVars : [
		'action',
		'previousProviderType'
	],
	#category : 'Iceberg-UI-Tests-Dialogs',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Dialogs'
}

{ #category : 'running' }
IceGitHubNewPullRequestActionTest >> newFixture [

	^ IceSinglePackageFixture inGit
]

{ #category : 'running' }
IceGitHubNewPullRequestActionTest >> setUp [

	super setUp.
	self repository addRemote: (IceGitRemote name: 'origin' url: 'git@github.com:owner/name.git').
	previousProviderType := IceCredentialsProvider providerType.
	IceCredentialsProvider providerType: IceCredentialsProviderMock.
	action := IceGitHubNewPullRequestActionMock new
		          repository: self repository;
		          remote: self repository origin;
		          context: (IceTipRepositoryBrowser onRepository: self repository);
		          yourself
]

{ #category : 'private' }
IceGitHubNewPullRequestActionTest >> storePassword: aString [

	IceCredentialsProviderMock store
		storeCredential: (IcePlaintextCredentials new
			 username: 'someone';
			 password: aString;
			 yourself)
		forHostname: 'github.com'
]

{ #category : 'running' }
IceGitHubNewPullRequestActionTest >> tearDown [

	IceCredentialsProvider providerType: previousProviderType.
	IceCredentialsProviderMock reset.
	super tearDown
]

{ #category : 'tests' }
IceGitHubNewPullRequestActionTest >> testCancelledTokenDoesNotOpenTheWindow [

	| titles |
	self storePassword: 'account password'.

	titles := OrderedCollection new.
	SpWindowSimulateOpenModal value: [ :window | titles add: window title ] during: [ action execute ].

	self assert: titles asArray equals: #( 'Please log in to github.com' ).
	self assert: (IceCredentialsProviderMock store plaintextCredentialForHostname: 'github.com') password equals: 'account password'
]

{ #category : 'tests' }
IceGitHubNewPullRequestActionTest >> testRefusedCredentialsAreReplacedByATokenBeforeTheWindowOpens [

	| titles |
	self storePassword: 'account password'.

	titles := OrderedCollection new.
	SpWindowSimulateOpenModal
		value: [ :window |
			titles add: window title.
			window title = 'Please log in to github.com' ifTrue: [
				window presenter passwordInput text: 'valid token'.
				window triggerOkAction ] ]
		during: [ action execute ].

	self assert: titles asArray equals: #( 'Please log in to github.com' 'New pull request' ).
	self assert: (IceCredentialsProviderMock store plaintextCredentialForHostname: 'github.com') password equals: 'valid token'
]

{ #category : 'tests' }
IceGitHubNewPullRequestActionTest >> testStoredTokenOpensTheWindow [
	"Many users store a token as if it was a password"

	| window |
	self storePassword: 'valid token'.

	SpWindowSimulateOpenModal value: [ :aWindow | window := aWindow ] during: [ action execute ].

	self assert: window title equals: 'New pull request'
]

{ #category : 'tests' }
IceGitHubNewPullRequestActionTest >> testValidCredentialsWithoutPermissionsOpenTheWindow [
	"GitHub could omit the permissions for some kinds of valid tokens."

	| titles |
	self storePassword: 'account password'.
	action isTokenValid: true.

	titles := OrderedCollection new.
	SpWindowSimulateOpenModal value: [ :window | titles add: window title ] during: [ action execute ].

	self assert: titles asArray equals: #( 'New pull request' )
]
