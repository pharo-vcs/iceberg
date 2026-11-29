Class {
	#name : 'IceLibgitRepositoryTest',
	#superclass : 'TestCase',
	#category : 'Iceberg-Tests',
	#package : 'Iceberg-Tests'
}

{ #category : 'tests' }
IceLibgitRepositoryTest >> testLocalRepositoriesLocation [

	self assert: IceLibgitRepository localRepositoriesLocation exists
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
