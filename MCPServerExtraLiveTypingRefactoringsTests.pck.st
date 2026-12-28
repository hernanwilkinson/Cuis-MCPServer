'From Cuis7.11 [latest update: #8442] on 28 December 2026 at 5:00:29 pm'!
'Description Test that moving an instance variable in the actual scope fails when the one it is reached through held nothing'!
!provides: 'MCPServerExtraLiveTypingRefactoringsTests' '1.16.0'!
!requires: 'MCPServerTests' '0.0.0' '*.*.*'!
!requires: 'MCPServerExtraLiveTypingRefactorings' '0.0.0' '*.*.*'!
SystemOrganization addCategory: #MCPServerExtraLiveTypingRefactoringsTests!


!classDefinition: #MCPExtraRefactoringToolBoxInActualScopeTest category: #MCPServerExtraLiveTypingRefactoringsTests!
MCPToolBoxTest subclass: #MCPExtraRefactoringToolBoxInActualScopeTest
	instanceVariableNames: 'probeClass'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'MCPServerExtraLiveTypingRefactoringsTests'!
!classDefinition: 'MCPExtraRefactoringToolBoxInActualScopeTest class' category: #MCPServerExtraLiveTypingRefactoringsTests!
MCPExtraRefactoringToolBoxInActualScopeTest class
	instanceVariableNames: ''!


!MCPExtraRefactoringToolBoxInActualScopeTest methodsFor: 'running' stamp: 'HAW 7/Sep/2026, 9:49:32 pm (UTC)'!
setUp

	super setUp.
	probeClass := Object subclass: #MCPExtraLiveTypingRefactoringProbe
		instanceVariableNames: ''
		classVariableNames: ''
		poolDictionaries: ''
		category: self classCategoryOfTestData! !

!MCPExtraRefactoringToolBoxInActualScopeTest methodsFor: 'test support' stamp: 'HAW 25/Sep/2026, 3:46:06 pm (UTC)'!
apply: aToolName inActualScopeWith: anArguments

	"Ask the tool that applies the refactoring over the scope it is told for the actual one,
	which is how a client reaches the refactoring LiveTyping makes possible now that it is
	not offered under a name of its own."

	anArguments
		at: MCPRefactoringToolBox scopePropertyName
		put: MCPActualScopeRefactoringDecorator actualScopeName.

	^(self toolNamed: aToolName) valueWithArguments: anArguments! !

!MCPExtraRefactoringToolBoxInActualScopeTest methodsFor: 'test support' stamp: 'HAW 28/Dec/2026, 7:59:19 pm (UTC)'!
compileProbeAskingAParameter

	probeClass compile: 'mcpAsk: aTarget

	^aTarget printString' classified: 'probing'.
	(probeClass >> #mcpAsk:) initializeTypeInformation! !

!MCPExtraRefactoringToolBoxInActualScopeTest methodsFor: 'test support' stamp: 'HAW 1/Sep/2026, 4:31:15 pm (UTC)'!
compileProbeHoldingATarget

	"Give the probe an instance variable that LiveTyping sees hold a target while the code runs,
	which is the class a refactoring in the actual scope moves to without being told, and
	answer the target."

	| targetClass |

	targetClass := Object subclass: #MCPExtraLiveTypingRefactoringTarget
		instanceVariableNames: ''
		classVariableNames: ''
		poolDictionaries: ''
		category: self classCategoryOfTestData.
	probeClass := Object subclass: #MCPExtraLiveTypingRefactoringProbe
		instanceVariableNames: 'moved holder'
		classVariableNames: ''
		poolDictionaries: ''
		category: self classCategoryOfTestData.
	probeClass compile: 'mcpInitialize

	holder := MCPExtraLiveTypingRefactoringTarget new.
	moved := 42' classified: 'probing'.
	probeClass compile: 'mcpAskTheHolder

	^holder printString' classified: 'probing'.
	(probeClass >> #mcpInitialize) initializeTypeInformation.
	probeClass new mcpInitialize.

	^targetClass! !

!MCPExtraRefactoringToolBoxInActualScopeTest methodsFor: 'test support' stamp: 'HAW 28/Dec/2026, 7:59:36 pm (UTC)'!
compileProbeHoldingNothing

	probeClass := Object subclass: #MCPExtraLiveTypingRefactoringProbe
		instanceVariableNames: 'moved holder'
		classVariableNames: ''
		poolDictionaries: ''
		category: self classCategoryOfTestData.
	probeClass compile: 'mcpAskTheHolder

	^holder printString' classified: 'probing'! !

!MCPExtraRefactoringToolBoxInActualScopeTest methodsFor: 'test support' stamp: 'HAW 25/Aug/2026, 12:28:39 pm (UTC)'!
compileProbeSending: aCallerSource

	probeClass compile: 'mcpFirst: aFirst second: aSecond

	^aFirst' classified: 'probing'.
	probeClass compile: aCallerSource classified: 'probing'.
	(probeClass >> #mcpCaller) initializeTypeInformation.
	probeClass new mcpCaller
! !

!MCPExtraRefactoringToolBoxInActualScopeTest methodsFor: 'test support' stamp: 'HAW 25/Sep/2026, 3:08:48 pm (UTC)'!
gatherFirstParameterOf: aSelector

	^self apply: MCPExtraRefactoringToolBox extractParameterObjectToolName inActualScopeWith: (Dictionary new
		at: 'className' put: 'MCPExtraLiveTypingRefactoringProbe';
		at: 'selector' put: aSelector;
		at: 'newClassName' put: 'MCPExtraLiveTypingRefactoringParameters';
		at: 'parameterNames' put: 'aFirst';
		yourself)! !

!MCPExtraRefactoringToolBoxInActualScopeTest methodsFor: 'test support' stamp: 'HAW 28/Dec/2026, 8:00:13 pm (UTC)'!
makeProbeAlsoHold: anObject

	probeClass compile: 'mcpHold: anObject

	holder := anObject' classified: 'probing'.
	probeClass new mcpHold: anObject! !

!MCPExtraRefactoringToolBoxInActualScopeTest methodsFor: 'test support' stamp: 'HAW 28/Dec/2026, 8:00:26 pm (UTC)'!
moveInstanceVariable: aVariableName toTheClassHeldBy: anAccessingVariableName

	^self apply: MCPExtraRefactoringToolBox moveInstanceVariableToolName inActualScopeWith: (Dictionary new
		at: 'className' put: probeClass name;
		at: 'variableName' put: aVariableName;
		at: 'accessingThrough' put: anAccessingVariableName;
		yourself)! !

!MCPExtraRefactoringToolBoxInActualScopeTest methodsFor: 'test support' stamp: 'HAW 28/Dec/2026, 7:59:19 pm (UTC)'!
moveMethod: aSelector toTheClassHeldBy: aReceiverName

	^self apply: MCPExtraRefactoringToolBox moveMethodToolName inActualScopeWith: (Dictionary new
		at: 'className' put: probeClass name;
		at: 'selector' put: aSelector;
		at: 'receiver' put: aReceiverName;
		yourself)! !

!MCPExtraRefactoringToolBoxInActualScopeTest methodsFor: 'test support' stamp: 'HAW 25/Aug/2026, 12:28:39 pm (UTC)'!
parameterObjectClass

	^Smalltalk classNamed: 'MCPExtraLiveTypingRefactoringParameters'
! !

!MCPExtraRefactoringToolBoxInActualScopeTest methodsFor: 'tests' stamp: 'HAW 26/Aug/2026, 7:37:02 pm (UTC)'!
testGatheringParametersInTheActualScopeAnswersTheMethodsItChanged

	self compileProbeSending: 'mcpCaller

	^self mcpFirst: 1 second: 2'.

	self
		assert: (self gatherFirstParameterOf: 'mcpFirst:second:')
		equals: 'Refactoring applied. 2 methods changed:
MCPExtraLiveTypingRefactoringProbe>>#mcpCaller
MCPExtraLiveTypingRefactoringProbe>>#second:mCPExtraLiveTypingRefactoringParameters:
1 method removed:
MCPExtraLiveTypingRefactoringProbe>>#mcpFirst:second:'

! !

!MCPExtraRefactoringToolBoxInActualScopeTest methodsFor: 'tests' stamp: 'HAW 25/Sep/2026, 3:46:06 pm (UTC)'!
testGatheringParametersTakesTheActualScopeThroughTheToolThatWorksOverAScope

	"The send inside the ifTrue: is to a variable LiveTyping never saw hold anything, so the
	actual scope leaves it as it was, which no other scope of that tool can tell apart."

	self compileProbeSending: 'mcpCaller

	| anythingElse |

	self mcpFirst: 1 second: 2.
	false ifTrue: [ anythingElse mcpFirst: 3 second: 4 ]'.

	(self toolNamed: MCPExtraRefactoringToolBox extractParameterObjectToolName)
		valueWithArguments: (Dictionary new
			at: 'className' put: probeClass name;
			at: 'selector' put: 'mcpFirst:second:';
			at: 'newClassName' put: 'MCPExtraLiveTypingRefactoringParameters';
			at: 'parameterNames' put: 'aFirst';
			at: MCPRefactoringToolBox scopePropertyName put: MCPActualScopeRefactoringDecorator actualScopeName;
			yourself).

	self assert: ((probeClass sourceCodeAt: #mcpCaller)
		includesSubstring: 'anythingElse mcpFirst: 3 second: 4' caseSensitive: true).
	self assert: (self parameterObjectClass instVarNames includes: 'first')! !

!MCPExtraRefactoringToolBoxInActualScopeTest methodsFor: 'tests' stamp: 'HAW 28/Dec/2026, 7:59:36 pm (UTC)'!
testMovingAMethodInTheActualScopeFailsWhenLiveTypingSawTheInstanceVariableHoldNothing

	self compileProbeHoldingNothing.

	self
		should: [ self moveMethod: 'mcpAskTheHolder' toTheClassHeldBy: 'holder' ]
		raise: Error
		withExceptionDo: [ :anError |
			self
				assert: anError messageText
				equals: (MCPMoveMethodInActualScopeDecorator noClassSeenErrorDescriptionFor: 'holder').
			self assert: (probeClass includesSelector: #mcpAskTheHolder) ]! !

!MCPExtraRefactoringToolBoxInActualScopeTest methodsFor: 'tests' stamp: 'HAW 28/Dec/2026, 7:59:55 pm (UTC)'!
testMovingAMethodInTheActualScopeFailsWhenLiveTypingSawTheParameterHoldNothing

	self compileProbeAskingAParameter.

	self
		should: [ self moveMethod: 'mcpAsk:' toTheClassHeldBy: 'aTarget' ]
		raise: Error
		withExceptionDo: [ :anError |
			self
				assert: anError messageText
				equals: (MCPMoveMethodInActualScopeDecorator noClassSeenErrorDescriptionFor: 'aTarget').
			self assert: ((probeClass sourceCodeAt: #mcpAsk:)
				includesSubstring: 'aTarget printString' caseSensitive: true) ]! !

!MCPExtraRefactoringToolBoxInActualScopeTest methodsFor: 'tests' stamp: 'HAW 25/Sep/2026, 3:08:49 pm (UTC)'!
testMovingAMethodInTheActualScopeTakesItToTheClassLiveTypingSaw

	| targetClass |

	targetClass := self compileProbeHoldingATarget.

	self apply: MCPExtraRefactoringToolBox moveMethodToolName inActualScopeWith: (Dictionary new
		at: 'className' put: probeClass name;
		at: 'selector' put: 'mcpAskTheHolder';
		at: 'receiver' put: 'holder';
		yourself).

	self assert: (targetClass includesSelector: #mcpAskTheHolder)! !

!MCPExtraRefactoringToolBoxInActualScopeTest methodsFor: 'tests' stamp: 'HAW 28/Dec/2026, 7:59:19 pm (UTC)'!
testMovingAMethodInTheActualScopeTakesItToTheClassLiveTypingSawAParameterHold

	| targetClass |

	targetClass := self compileProbeHoldingATarget.
	self compileProbeAskingAParameter.
	probeClass new mcpAsk: targetClass new.

	self moveMethod: 'mcpAsk:' toTheClassHeldBy: 'aTarget'.

	self assert: (targetClass includesSelector: #mcpAsk)! !

!MCPExtraRefactoringToolBoxInActualScopeTest methodsFor: 'tests' stamp: 'HAW 28/Dec/2026, 8:00:26 pm (UTC)'!
testMovingAnInstanceVariableInTheActualScopeFailsWhenLiveTypingSawTheOneItIsReachedThroughHoldNothing

	self compileProbeHoldingNothing.

	self
		should: [ self moveInstanceVariable: 'moved' toTheClassHeldBy: 'holder' ]
		raise: Error
		withExceptionDo: [ :anError |
			self
				assert: anError messageText
				equals: (MCPMoveInstanceVariableInActualScopeDecorator noClassSeenErrorDescriptionFor: 'holder').
			self assert: (probeClass instVarNames includes: 'moved') ]! !

!MCPExtraRefactoringToolBoxInActualScopeTest methodsFor: 'tests' stamp: 'HAW 25/Sep/2026, 3:08:49 pm (UTC)'!
testMovingAnInstanceVariableInTheActualScopeTakesItToTheClassLiveTypingSaw

	"The class it is moved to is not named: it is the one LiveTyping saw the instance variable
	it is reached through hold."

	| targetClass |

	targetClass := self compileProbeHoldingATarget.

	self apply: MCPExtraRefactoringToolBox moveInstanceVariableToolName inActualScopeWith: (Dictionary new
		at: 'className' put: probeClass name;
		at: 'variableName' put: 'moved';
		at: 'accessingThrough' put: 'holder';
		yourself).

	self assert: (targetClass instVarNames includes: 'moved').
	self deny: (probeClass instVarNames includes: 'moved')! !

!MCPExtraRefactoringToolBoxInActualScopeTest methodsFor: 'tests' stamp: 'HAW 25/Sep/2026, 3:46:06 pm (UTC)'!
testMovingAnInstanceVariableTakesTheActualScopeThroughTheToolThatIsToldTheClass

	"The tool that moves is told the class to move to and knows no scope of its own, so the
	actual scope is what the decorator adds to it, and it needs no targetClassName."

	| targetClass |

	targetClass := self compileProbeHoldingATarget.

	(self toolNamed: MCPExtraRefactoringToolBox moveInstanceVariableToolName)
		valueWithArguments: (Dictionary new
			at: 'className' put: probeClass name;
			at: 'variableName' put: 'moved';
			at: 'accessingThrough' put: 'holder';
			at: MCPRefactoringToolBox scopePropertyName put: MCPActualScopeRefactoringDecorator actualScopeName;
			yourself).

	self assert: (targetClass instVarNames includes: 'moved')! !

!MCPExtraRefactoringToolBoxInActualScopeTest methodsFor: 'tests' stamp: 'HAW 28/Dec/2026, 8:00:13 pm (UTC)'!
testTheClassToMoveAMethodToInTheActualScopeIsObjectWhenLiveTypingSawUnrelatedClassesHeld

	"The class is asked for instead of moving to it, because moving would leave a method in Object."

	self compileProbeHoldingATarget.
	self makeProbeAlsoHold: 3.

	self
		assert: ((self toolNamed: MCPExtraRefactoringToolBox moveMethodToolName)
			classHeldBy: 'holder'
			in: probeClass >> #mcpAskTheHolder)
		equals: Object! !

!MCPExtraRefactoringToolBoxInActualScopeTest methodsFor: 'tools under test' stamp: 'HAW 25/Sep/2026, 3:09:17 pm (UTC)'!
toolBoxClasses

	^{ MCPExtraRefactoringToolBox }! !

!MCPExtraRefactoringToolBoxInActualScopeTest methodsFor: 'tools under test' stamp: 'HAW 7/Sep/2026, 8:50:03 pm (UTC)'!
toolDecoratorClasses

	^{
		MCPExtractParameterObjectInActualScopeDecorator.
		MCPMoveInstanceVariableInActualScopeDecorator.
		MCPMoveMethodInActualScopeDecorator }! !

!MCPExtraRefactoringToolBoxInActualScopeTest class methodsFor: 'test data' stamp: 'HAW 25/Aug/2026, 12:28:39 pm (UTC)'!
classCategoryOfTestData

	^'__MCPExtraLiveTypingRefactoringTestData__'
! !

!MCPExtraRefactoringToolBoxInActualScopeTest class methodsFor: 'test data' stamp: 'HAW 7/Sep/2026, 10:27:21 pm (UTC)'!
classNamePrefixOfTestData

	^'MCPExtraLiveTypingRefactoring'! !
