"
I check how `IceGitHubAPI` sends the credentials and what it does when GitHub refuses them. The credentials are made up, the answers of GitHub are built by hand and no test uses the network.
"
Class {
	#name : 'IceGitHubAPITest',
	#superclass : 'TestCase',
	#instVars : [
		'api',
		'previousProviderType'
	],
	#category : 'Iceberg-UI-Tests-Dialogs',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Dialogs'
}

{ #category : 'private' }
IceGitHubAPITest >> authorizationHeader [

	^ (api newRequestTo: 'user') request headers at: 'Authorization'
]

{ #category : 'running' }
IceGitHubAPITest >> setUp [

	super setUp.
	previousProviderType := IceCredentialsProvider providerType.
	IceCredentialsProvider providerType: IceCredentialsProviderMock.
	api := IceGitHubAPI new
]

{ #category : 'running' }
IceGitHubAPITest >> tearDown [

	IceCredentialsProvider providerType: previousProviderType.
	IceCredentialsProviderMock reset.
	super tearDown
]

{ #category : 'tests' }
IceGitHubAPITest >> testABlankTokenIsNotAccepted [

	| isOkEnabled |
	api credentials: (IcePlaintextCredentials new
		 username: 'someone';
		 password: 'account password';
		 yourself).

	SpWindowSimulateOpenModal
		value: [ :window |
			window presenter passwordInput text: '  '.
			isOkEnabled := window presenter isOkEnabled ]
		during: [ self should: [ api askForToken ] raise: LGitNoCredentialsProvided ].
	self deny: isOkEnabled
]

{ #category : 'tests' }
IceGitHubAPITest >> testEnsureCredentialsAnswersTheCredentialsThatTheUserGives [

	| credentials |
	SpWindowSimulateOpenModal
		value: [ :window |
			window presenter usernameInput text: 'someone'.
			window presenter passwordInput text: 'made-up token'.
			window triggerOkAction ]
		during: [ credentials := IceGitHubAPI ensureCredentials ].

	self assert: credentials username equals: 'someone'.
	self assert: credentials password equals: 'made-up token'
]

{ #category : 'tests' }
IceGitHubAPITest >> testOtherResponsesDoNotAskForAToken [

	| isAsked |
	isAsked := false.
	SpWindowSimulateOpenModal value: [ :window | isAsked := true ] during: [
		api
			handleUnauthorized: (ZnResponse ok: (ZnEntity text: '{}'));
			handleUnauthorized: (ZnResponse notFound: 'https://api.github.com/user' asZnUrl) ].
	self deny: isAsked
]

{ #category : 'tests' }
IceGitHubAPITest >> testRefusedTokenCredentialsAreReplaced [

	| provider stored |
	provider := IceCredentialsProvider defaultForHost: 'github.com'.
	IceCredentialsProviderMock store
		storeCredential: (IceTokenCredentials new
			 username: 'someone';
			 token: 'old token';
			 yourself)
		forHostname: 'github.com'.

	SpWindowSimulateOpenModal
		value: [ :window |
			window presenter passwordInput text: 'made-up token'.
			window triggerOkAction ]
		during: [ self should: [ api askForToken ] raise: IceAuthenticationError ].

	stored := provider plaintextCredentials.
	self assert: stored username equals: 'someone'.
	self assert: stored password equals: 'made-up token'
]

{ #category : 'tests' }
IceGitHubAPITest >> testRequestsDoNotKeepTheirConnectionOpen [

	self assert: (api newRequestTo: 'user') isOneShot
]

{ #category : 'tests' }
IceGitHubAPITest >> testTokenCredentialsAreSentAsBearer [

	api credentials: (IceTokenCredentials new
		 username: 'someone';
		 token: 'made-up token';
		 yourself).
	self assert: self authorizationHeader equals: 'Bearer made-up token'
]

{ #category : 'tests' }
IceGitHubAPITest >> testTokenStoredAsPasswordIsSentAsBasic [

	api credentials: (IcePlaintextCredentials new
		 username: 'someone';
		 password: 'made-up token';
		 yourself).
	self assert: self authorizationHeader equals: 'Basic c29tZW9uZTptYWRlLXVwIHRva2Vu'
]

{ #category : 'tests' }
IceGitHubAPITest >> testUnauthorizedAsksForAToken [

	| refusal stored |
	api credentials: (IcePlaintextCredentials new
		 username: 'someone';
		 password: 'account password';
		 yourself).

	SpWindowSimulateOpenModal
		value: [ :window |
			refusal := window presenter refusalLabel label.
			window presenter passwordInput text: 'made-up token'.
			window triggerOkAction ]
		during: [ self should: [ api handleUnauthorized: (ZnResponse unauthorized: 'Basic') ] raise: IceAuthenticationError ].

	self assert: refusal equals: 'GitHub refused the credentials of the user someone.'.
	stored := IceCredentialsProviderMock store plaintextCredentialForHostname: 'github.com'.
	self assert: stored class equals: IcePlaintextCredentials.
	self assert: stored username equals: 'someone'.
	self assert: stored password equals: 'made-up token'
]
