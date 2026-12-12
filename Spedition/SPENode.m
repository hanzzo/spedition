//
//  SPENode.m
//  Spedition
//
//  Created by Hanzzo on 15.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPENode.h"
#define C_NODE_NODE_ID      @"SPENode_nodeId"
#define C_NODE_NAME         @"SPENode_name"
#define C_NODE_IS_CITY      @"SPENode_isCity"
#define C_NODE_ADJ_NODES    @"SPENode_adjNodes"
#define C_NODE_IS_CLOSED    @"SPENode_isClosed"
#define C_NODE_X_COORD      @"SPENode_xCoord"
#define C_NODE_Y_COORD      @"SPENode_yCoord"

@implementation SPENode

-(void)encodeWithCoder:(NSCoder *)aCoder
{
    [aCoder encodeObject:self.nodeId forKey:C_NODE_NODE_ID];
    [aCoder encodeObject:self.name forKey:C_NODE_NAME];
    [aCoder encodeBool:self.isCity forKey:C_NODE_IS_CITY];
    [aCoder encodeObject:self.adjNodes forKey:C_NODE_ADJ_NODES];
    [aCoder encodeBool:self.isClosed forKey:C_NODE_IS_CLOSED];
    [aCoder encodeFloat:self.xCoord forKey:C_NODE_X_COORD];
    [aCoder encodeFloat:self.yCoord forKey:C_NODE_Y_COORD];

}

-(id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super init];
    if(self)
    {
        self.nodeId = [aDecoder decodeObjectForKey:C_NODE_NODE_ID];
        self.name = [aDecoder decodeObjectForKey:C_NODE_NAME];
        self.isCity = [aDecoder decodeBoolForKey:C_NODE_IS_CITY];
        self.adjNodes = [aDecoder decodeObjectForKey:C_NODE_ADJ_NODES];
        self.isClosed = [aDecoder decodeBoolForKey:C_NODE_IS_CLOSED];
        self.xCoord = [aDecoder decodeFloatForKey:C_NODE_X_COORD];
        self.yCoord = [aDecoder decodeFloatForKey:C_NODE_Y_COORD];

    }
    return self;
}

-(NSString *)description
{
    return self.name;
}

- (instancetype)initCityWithId:(NSString *)cityId withName:(NSString *)name withXCoord:(float)xCoord withYCoord:(float)yCoord
{
    return [self initWithId:cityId withName:name isCity:YES  withXCoord:xCoord withYCoord:yCoord];
}

- (instancetype)initRoadWithId:(NSString *)roadId withXCoord:(float)xCoord withYCoord:(float)yCoord
{
    
    return [self initWithId:roadId withName:roadId isCity:NO  withXCoord:xCoord withYCoord:yCoord];
}

- (instancetype)initWithId:(NSString *)nodeId
                  withName:(NSString *)name
                    isCity:(BOOL)isCity
                withXCoord:(float)xCoord
                withYCoord:(float)yCoord
{
    self = [super init];
    if(self)
    {
        self.nodeId = nodeId;
        self.name = name;
        self.isCity = isCity;
        self.xCoord = xCoord;
        self.yCoord = yCoord;


    }

    return self;
}

-(void)closeRoad
{
    self.isClosed = YES;
    for(SPENode* adjnode in self.adjNodes)
    {
        NSMutableArray* adjMut = [adjnode.adjNodes mutableCopy];
        [adjMut removeObject:self];
        adjnode.adjNodes = [adjMut copy];
    }
}

-(void)openRoad
{
    self.isClosed = NO;
    for(SPENode* adjnode in self.adjNodes)
    {
        NSMutableArray* adjMut = [adjnode.adjNodes mutableCopy];
        [adjMut addObject:self];
        adjnode.adjNodes = [adjMut copy];
    }
}

- (NSArray *)findRouteTo:(SPENode *)target via:(SPENode *)viaNode via2:(SPENode *)viaNode2
{
    NSArray* firstPart = [self findRouteTo:viaNode];
    firstPart = [[firstPart reverseObjectEnumerator] allObjects];

    NSArray* secondPart = [viaNode findRouteTo:viaNode2];
    secondPart = [[secondPart reverseObjectEnumerator] allObjects];
    NSMutableArray* secondPartCut = [secondPart mutableCopy];
    [secondPartCut removeObjectAtIndex:0];

    NSArray* thirdPart = [viaNode2 findRouteTo:target];
    thirdPart = [[thirdPart reverseObjectEnumerator] allObjects];
    NSMutableArray* thirdPartCut = [thirdPart mutableCopy];
    [thirdPartCut removeObjectAtIndex:0];

    NSArray* result = [[firstPart arrayByAddingObjectsFromArray:secondPartCut] arrayByAddingObjectsFromArray:thirdPartCut];

    return [[result reverseObjectEnumerator] allObjects];
}


- (NSArray *)findRouteTo:(SPENode *)target via:(SPENode *)viaNode
{
    NSArray* firstPart = [self findRouteTo:viaNode];
    firstPart = [[firstPart reverseObjectEnumerator] allObjects];

    NSArray* secondPart = [viaNode findRouteTo:target];
    secondPart = [[secondPart reverseObjectEnumerator] allObjects];

    NSArray* result = [firstPart arrayByAddingObjectsFromArray:secondPart];
    return [[result reverseObjectEnumerator] allObjects];
}

- (NSArray *)findRouteTo:(SPENode *)target
{
    if(self == target) return nil;
    if(target.isClosed) return nil;
    
    /*Breadth-first search*/

    NSMutableSet *visitedNodes = [NSMutableSet setWithObject:self];
    NSMutableArray *queue = [NSMutableArray arrayWithObject:self];

    while ([queue count] > 0)
    {
        NSArray *newNodes = [((SPENode *)[queue objectAtIndex:0]).adjNodes copy];
        for (SPENode *newNode in newNodes)
        {
            if (![visitedNodes containsObject:newNode])
            {
                newNode.cameFrom = [queue objectAtIndex:0];
                [visitedNodes addObject:newNode];

                if(newNode == target)
                {
                    NSMutableArray *path = [NSMutableArray array];
                    [path addObject:target];
                    
                    SPENode *back = newNode.cameFrom;
                    while(back)
                    {
                        [path addObject:back];
                        back = back.cameFrom;
                    }

                    for(SPENode *n in visitedNodes)
                        n.cameFrom = nil;
                    
                    return [path copy];
                }

                [queue addObject:newNode];
            }
        }

        [queue removeObjectAtIndex:0];
    }

    for(SPENode *n in visitedNodes)
        n.cameFrom = nil;

    return nil;


}
@end
