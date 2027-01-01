Class {
	#name : 'IceLibgitRepositoryTest',
	#superclass : 'TestCase',
	#category : 'Iceberg-Tests-Git',
	#package : 'Iceberg-Tests',
	#tag : 'Git'
}

{ #category : 'tests' }
IceLibgitRepositoryTest >> testDescriptionWithBadLocation [

	| repository |
	repository := IceLibgitRepository new.
	repository location: FileSystem memory / 'missing'.

	self assert: repository description equals: 'Bad location: /missing'
]

{ #category : 'tests' }
IceLibgitRepositoryTest >> testDescriptionWithoutLocation [

	self assert: IceLibgitRepository new description equals: 'Not specified location'
]

{ #category : 'tests' }
IceLibgitRepositoryTest >> testIsACloneOfItsOriginWhicheverWayItsUrlIsWritten [
	"Metacello asks with the scp URL of a GitHub project; a clone made over https is a clone of it all the same"

	| fixture repository |
	fixture := IceSinglePackageFixture inGit.
	fixture packageName1: 'Foo'.
	fixture setUp.
	[
		repository := fixture repository.
		repository addRemote: (IceGitRemote name: 'origin' url: 'https://github.com/owner/name.git').
		self assert: (repository isCloneOfUrl: 'https://github.com/owner/name.git').
		self assert: (repository isCloneOfUrl: 'git@github.com:owner/name.git').
		self assert: (repository isCloneOfUrl: 'https://github.com/owner/name').
		self deny: (repository isCloneOfUrl: 'git@github.com:owner/other.git').
		self deny: (repository isCloneOfUrl: 'not a url') ] ensure: [ fixture tearDown ]
]

{ #category : 'tests' }
IceLibgitRepositoryTest >> testLocalRepositoriesLocation [

	self assert: IceLibgitRepository localRepositoriesLocation exists
]

{ #category : 'tests' }
IceLibgitRepositoryTest >> testOutgoingCommitsWithoutCommitIsEmpty [
	"A new repository has an unborn branch: there is nothing to push yet"

	| directory repository |
	directory := FileLocator temp asFileReference / ('iceberg-unborn-' , UUID new asString).
	[
		repository := IceRepositoryCreator new
			              location: directory;
			              createNewRepositoryNamed: 'unborn'.
		repository addRemote: (IceGitRemote name: 'origin' url: 'git@github.com:owner/unborn.git').

		self assertEmpty: (repository outgoingCommitsTo: repository remotes first) ] ensure: [ directory ensureDeleteAll ]
]

{ #category : 'tests' }
IceLibgitRepositoryTest >> testSetReferenceCommitWithoutLocation [

	| repository commit |
	repository := IceLibgitRepository new.
	commit := IceUnknownCommit new
		id: '1234567';
		repository: repository;
		yourself.

	repository workingCopy referenceCommit: commit.

	self assert: repository workingCopy referenceCommit equals: commit
]

{ #category : 'tests' }
IceLibgitRepositoryTest >> testSharedRepositoriesLocation [

	self assert: IceLibgitRepository sharedRepositoriesLocation exists
]

{ #category : 'tests' }
IceLibgitRepositoryTest >> testSharedRepositoriesLocationDefaultsToIcebergInHome [
	"The settings declare home/iceberg as the default location for shared repositories"

	| previousLocation |
	previousLocation := IceLibgitRepository sharedRepositoriesLocation.
	IceLibgitRepository sharedRepositoriesLocation: nil.
	[ self assert: IceLibgitRepository sharedRepositoriesLocation equals: (FileLocator home / 'iceberg') asFileReference ] ensure: [
		IceLibgitRepository sharedRepositoriesLocation: previousLocation ]
]
