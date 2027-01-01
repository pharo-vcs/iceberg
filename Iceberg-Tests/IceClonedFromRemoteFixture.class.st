"
I am a fixture with a repository cloned from a bare repository that plays the remote, so the tests can fetch, pull and push without network.

## Variables

### Instance variables

- **remote** (`IceRemote`): the remote of the cloned repository, pointing to the bare repository.
- **remoteBranchName** (`String`): the branch of the remote the clone checks out.
- **repository** (`IceRepository`): the cloned repository.
- **pushRepository** (`IceRepository`): the bare repository used as remote.
"
Class {
	#name : 'IceClonedFromRemoteFixture',
	#superclass : 'IceNotYetClonedRepositoryFixture',
	#instVars : [
		'remote',
		'remoteBranchName',
		'repository',
		'pushRepository'
	],
	#category : 'Iceberg-Tests-Common-Fixtures',
	#package : 'Iceberg-Tests',
	#tag : 'Common-Fixtures'
}

{ #category : 'private' }
IceClonedFromRemoteFixture >> deleteAllForcingClose [
	
	self repository free. 
	super deleteAllForcingClose
]

{ #category : 'accessing' }
IceClonedFromRemoteFixture >> pushRepository [
	^ pushRepository
]

{ #category : 'accessing' }
IceClonedFromRemoteFixture >> remote [
	^ remote
]

{ #category : 'accessing' }
IceClonedFromRemoteFixture >> remoteBranchName [
	^ remoteBranchName ifNil: [ remoteBranchName  := 'master' ]
]

{ #category : 'accessing' }
IceClonedFromRemoteFixture >> remoteBranchName: aBranchName [
	
	remoteBranchName := aBranchName
]

{ #category : 'accessing' }
IceClonedFromRemoteFixture >> remoteRepository [
	^ remoteRepository
]

{ #category : 'accessing' }
IceClonedFromRemoteFixture >> repository [
	^ repository
]

{ #category : 'running' }
IceClonedFromRemoteFixture >> setUp [

	super setUp.
	remoteRepository := self ensureRemoteRepository.
	remoteRepository checkoutBranch: self remoteBranchName.
	remoteRepository workingCopy addPackageNamed: self packageName1.
	remoteRepository commitWithMessage: 'Initial commit'.

	pushRepository := factory newBareRepositoryNamed: 'pushRepository' withSubdirectory: ''.

	remote := self newRemoteNamed: 'origin' toRepository: pushRepository.
	remoteRepository addRemote: remote.
	remoteRepository pushTo: remote.
	repository := IceRepositoryCreator new
		              location: self location;
		              remote: remote;
		              cloneRepository;
		              repository.
	factory configureUserIdentityOf: repository.
	repository workingCopy: (IceRingWorkingCopy fromWorkingCopy: repository workingCopy).
	repository checkoutBranch: self remoteBranchName.

	"IceGitClone new
		location: self location;
		url: self factory defaultRemoteUrl;
		execute.
	repository := IceRepositoryCreator new.
	repository location: self location."
	repository pull
	"1 halt
	repository checkoutBranch: self remoteBranchName.
	repository addRemote: remote.
	repository workingCopy addPackageNamed: self packageName2.
	repository commitWithMessage: 'Initial local commit'."
]

{ #category : 'running' }
IceClonedFromRemoteFixture >> tearDown [
	factory tearDownWithRepository: repository.
	factory tearDownWithRepository: remoteRepository.
	super tearDown
]
