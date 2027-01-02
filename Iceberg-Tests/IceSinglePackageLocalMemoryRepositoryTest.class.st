Class {
	#name : 'IceSinglePackageLocalMemoryRepositoryTest',
	#superclass : 'IceSinglePackageLocalRepositoryTest',
	#category : 'Iceberg-Tests-Memory',
	#package : 'Iceberg-Tests',
	#tag : 'Memory'
}

{ #category : 'running' }
IceSinglePackageLocalMemoryRepositoryTest >> newFixture [
	^ IceSinglePackageFixture inMemory
]

{ #category : 'tests-branch' }
IceSinglePackageLocalMemoryRepositoryTest >> testCreateBranchOnUnknownCommitSignalsUnknownCommitError [

	| unknownCommit |
	unknownCommit := IceUnknownCommit new id: 'f14261792dfea9ea329468bb717cce9f88610b40'.
	[
		self repository createBranch: 'branch-on-unknown-commit' inCommit: unknownCommit.
		self fail ] on: IceUnknownCommitError do: [ :error | self assert: error commitId equals: unknownCommit id ]
]
