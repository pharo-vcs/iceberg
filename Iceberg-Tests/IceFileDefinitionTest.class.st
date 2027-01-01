Class {
	#name : 'IceFileDefinitionTest',
	#superclass : 'TestCase',
	#category : 'Iceberg-Tests-Changes',
	#package : 'Iceberg-Tests',
	#tag : 'Changes'
}

{ #category : 'accessing' }
IceFileDefinitionTest class >> bytesWithIlegalLeadingBytes [

	^ #[102 111 111 160 102 111 111]
]

{ #category : 'tests' }
IceFileDefinitionTest >> hexDumped: bytesWithIlegalLeadingBytes [
	
	^ String streamContents: [ :str |
		bytesWithIlegalLeadingBytes hexDumpOn: str max: Float infinity ].
]

{ #category : 'tests' }
IceFileDefinitionTest >> testContentsOfBinaryTextFileDefinitionInUtf8IsHexDumped [

	| definition hexDumped |
	hexDumped := self hexDumped: self class bytesWithIlegalLeadingBytes.
	
	definition := (IceFileDefinition
		named: 'aName'
		path: Path new
		contents: self class bytesWithIlegalLeadingBytes).
	
	self assert: definition contents equals: hexDumped.
]

{ #category : 'tests' }
IceFileDefinitionTest >> testContentsOfLargeBinaryFileDefinitionIsTruncated [

	| bytes otherBytes definition otherDefinition expected |
	bytes := #[137 80 78 71 13 10 26 10] , (ByteArray new: 10000 withAll: 255).
	otherBytes := bytes copy.
	otherBytes at: 9000 put: 0.
	definition := IceFileDefinition
		named: 'large.png'
		path: Path new
		contents: bytes.
	otherDefinition := IceFileDefinition
		named: 'large.png'
		path: Path new
		contents: otherBytes.
	expected := String streamContents: [ :str |
		str
			nextPutAll: 'Binary file (10008 bytes, sha256: ';
			nextPutAll: ((SHA256 hashMessage: bytes) hex copyFrom: 1 to: 12);
			nextPutAll: ', showing first 4096 bytes)';
			cr.
		bytes hexDumpOn: str max: 4096 ].

	self assert: definition contents equals: expected.
	self assert: (definition contents includesSubstring: '... truncated ...').
	self deny: definition contents equals: otherDefinition contents
]

{ #category : 'tests' }
IceFileDefinitionTest >> testContentsOfTextFileDefinitionInUtf16IsHexDumped [

	| text definition bytes |
	text := 'aTextInutf8 î áüÅå∫∂'.
	bytes := text encodeWith: #utf16.
	
	definition := (IceFileDefinition
		named: 'aName'
		path: Path new
		contents: bytes).
	
	self assert: definition contents equals: (self hexDumped: bytes).
]

{ #category : 'tests' }
IceFileDefinitionTest >> testContentsOfTextFileDefinitionInUtf8IsDecoded [

	| text definition |
	text := 'aTextInutf8 î áüÅå∫∂'.
	definition := (IceFileDefinition
		named: 'aName'
		path: Path new
		contents: text utf8Encoded).
	
	self assert: definition contents equals: text.
]
