"
I check that each error `IceTipInteractiveErrorVisitor` handles opens a dialog that explains it.

I signal the error in an action of a browser, on a repository without remotes, and close the dialog it opens without answering it. For example:

	self signal: IceNoRemote new.
	self assert: window title equals: 'Remote action failed'
"
Class {
	#name : 'IceTipInteractiveErrorVisitorTest',
	#superclass : 'IceAbstractTestCase',
	#instVars : [
		'browser',
		'window'
	],
	#category : 'Iceberg-UI-Tests-Browsers',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Browsers'
}

{ #category : 'asserting' }
IceTipInteractiveErrorVisitorTest >> assertDialogTitle: aTitle message: aMessage [

	self assert: window title equals: aTitle.
	self assert: window presenter getLabel equals: aMessage
]

{ #category : 'actions' }
IceTipInteractiveErrorVisitorTest >> closingDialogsDo: aBlock [
	"Keep the window of the dialog aBlock opens, which is closed without an answer"

	SpWindowSimulateOpenModal value: [ :aWindow | window := aWindow ] during: aBlock
]

{ #category : 'actions' }
IceTipInteractiveErrorVisitorTest >> execute: aBlock [

	self closingDialogsDo: [
		IceTipStandardAction new
			repository: self repository;
			message: 'Testing';
			action: aBlock;
			executeWithContext: browser ]
]

{ #category : 'running' }
IceTipInteractiveErrorVisitorTest >> newFixture [

	^ IceSinglePackageFixture inGit
]

{ #category : 'running' }
IceTipInteractiveErrorVisitorTest >> setUp [
	"The browser is not opened: the process of the UI would use the repository to draw it, at the same time as the test"

	super setUp.
	browser := IceTipRepositoryBrowser onRepository: self repository
]

{ #category : 'actions' }
IceTipInteractiveErrorVisitorTest >> signal: anError [

	self execute: [ anError signal ]
]

{ #category : 'tests' }
IceTipInteractiveErrorVisitorTest >> testAuthenticationError [

	self signal: (IceAuthenticationError new messageText: 'Wrong password').

	self assertDialogTitle: 'Iceberg authentication Error' message: 'Wrong password'
]

{ #category : 'tests' }
IceTipInteractiveErrorVisitorTest >> testCheckoutConflict [

	self signal: (IceCheckoutConflictError new messageText: '1 conflict prevents checkout').

	self assertDialogTitle: 'Iceberg conflicts while checking out' message: '1 conflict prevents checkout'
]

{ #category : 'tests' }
IceTipInteractiveErrorVisitorTest >> testCheckoutOverAnEditedFile [
	"Iceberg forces its own checkouts, so ask libgit for one that keeps the edited files"

	| target commit file handle |
	target := self repository headCommit.
	self repository workingCopy addPackageNamed: self packageName2.
	commit := self repository commitWithMessage: 'Add a package'.
	file := self repository location / self packageName2 / 'package.st'.
	file ensureDelete.
	file writeStreamDo: [ :stream | stream nextPutAll: 'edited' ].

	handle := self repository repositoryHandle.
	self execute: [ self repository handleLibgitError: [ handle checkout_treeish: (handle revparse: target id) object ] ].

	self assertDialogTitle: 'Iceberg conflicts while checking out' message: '1 conflict prevents checkout'.
	self assert: self repository headCommit equals: commit.
	self assert: file contents equals: 'edited'
]

{ #category : 'tests' }
IceTipInteractiveErrorVisitorTest >> testCloneLocationAlreadyExists [

	self signal: (IceCloneLocationAlreadyExists new location: 'some/path').

	self assertDialogTitle: 'Clone action failed' message: 'The clone location some/path already exists'
]

{ #category : 'tests' }
IceTipInteractiveErrorVisitorTest >> testCloneRemoteNotFound [

	self signal: (IceCloneRemoteNotFound new remoteUrl: 'some/url').

	self assertDialogTitle: 'Clone action failed' message: 'The clone remote some/url could not been found'
]

{ #category : 'tests' }
IceTipInteractiveErrorVisitorTest >> testExperimentalFeature [

	self signal: (IceExperimentalFeature new messageText: 'This is experimental').

	self assertDialogTitle: 'Warning!' message: 'This is experimental'
]

{ #category : 'tests' }
IceTipInteractiveErrorVisitorTest >> testGenericError [

	self signal: (IceGenericError new messageText: 'Something failed').

	self assert: window title equals: 'Error'.
	self assert: window presenter errorLabel text equals: 'Something failed'
]

{ #category : 'tests' }
IceTipInteractiveErrorVisitorTest >> testMergeAborted [

	self signal: (IceMergeAborted new messageText: 'There is nothing to merge').

	self assertDialogTitle: 'Automatic merge failed' message: 'There is nothing to merge'
]

{ #category : 'tests' }
IceTipInteractiveErrorVisitorTest >> testMergeAbortedWithoutMessage [

	self signal: IceMergeAborted new.

	self assert: window title equals: 'Automatic merge failed'.
	self assert: (window presenter getLabel beginsWith: 'Automatic (fast-forward) merge is not possible.')
]

{ #category : 'tests' }
IceTipInteractiveErrorVisitorTest >> testMissingCredentials [

	self signal: IceGitUsernameOrEmailNotFound new.

	self assert: window title equals: 'Please provide Git missing properties'.
	self assert: window presenter nameLabel label equals: 'user.name'.
	self assert: window presenter emailLabel label equals: 'user.email'
]

{ #category : 'tests' }
IceTipInteractiveErrorVisitorTest >> testNoCommitMessage [

	self signal: IceNoCommitMessage new.

	self assertDialogTitle: 'Warning!' message: IceNoCommitMessage defaultMessageText
]

{ #category : 'tests' }
IceTipInteractiveErrorVisitorTest >> testNoRemote [

	self signal: IceNoRemote new.

	self assert: window title equals: 'Remote action failed'.
	self assert: (window presenter getLabel beginsWith: 'There are no remotes defined for this repository.')
]

{ #category : 'tests' }
IceTipInteractiveErrorVisitorTest >> testNothingToCommit [

	self signal: IceNothingToCommit new.

	self assert: window title equals: 'There is nothing to commit.'
]

{ #category : 'tests' }
IceTipInteractiveErrorVisitorTest >> testPushWithoutRemote [

	| commit |
	commit := self repository headCommit.

	self closingDialogsDo: [
		IceTipPushCommand new
			context: browser;
			execute ].

	self assert: window title equals: 'Remote action failed'.
	self assert: self repository headCommit equals: commit.
	self assertEmpty: self repository remotes
]

{ #category : 'tests' }
IceTipInteractiveErrorVisitorTest >> testRemoteAlreadyExists [

	self signal: (IceRemoteAlreadyExistsError new remoteName: 'origin').

	self assert: window title equals: 'Remote "origin" already exists.'
]

{ #category : 'tests' }
IceTipInteractiveErrorVisitorTest >> testRemoteDesynchronized [

	self signal: (IceRemoteDesynchronized new remote: 'origin').

	self assert: window title equals: 'Remote repository out of sync!'.
	self assert: (window presenter getLabel beginsWith: 'Your repository is out of sync with remote origin.')
]

{ #category : 'tests' }
IceTipInteractiveErrorVisitorTest >> testShouldCommitBeforePull [

	self signal: IceShouldCommitBeforePull new.

	self assert: window title equals: 'You might loose your current changes!'.
	self assert: (window presenter getLabel beginsWith: 'Your repository has uncommitted changes.')
]

{ #category : 'tests' }
IceTipInteractiveErrorVisitorTest >> testUnknownCommit [

	self signal: (IceUnknownCommitError new commitId: 'abc123').

	self assert: window title equals: 'Error'.
	self assert: (window presenter errorLabel text beginsWith: 'The commit abc123 is not in the repository')
]

{ #category : 'tests' }
IceTipInteractiveErrorVisitorTest >> testWorkingCopyDesynchronized [

	self signal: IceWorkingCopyDesyncronized new.

	self assert: window title equals: 'Loaded code out of sync!'.
	self assert: (window presenter getLabel beginsWith: 'Your loaded code is not synchronized')
]
