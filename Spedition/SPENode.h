//
//  SPENode.h
//  Spedition
//
//  Created by Hanzzo on 15.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface SPENode : NSObject <NSCoding>

- (instancetype)initCityWithId:(NSString *)cityId
                      withName:(NSString *)name
                    withXCoord:(float)xCoord
                    withYCoord:(float)yCoord;

- (instancetype)initRoadWithId:(NSString *)roadId
                    withXCoord:(float)xCoord
                    withYCoord:(float)yCoord;

- (instancetype)initWithId:(NSString *)nodeId
                  withName:(NSString *)name
                    isCity:(BOOL)isCity
                withXCoord:(float)xCoord
                withYCoord:(float)yCoord;

@property NSString *nodeId;
@property NSString *name;
@property BOOL isCity;
@property NSArray *adjNodes;
@property BOOL isClosed;
@property float xCoord;
@property float yCoord;


@property SPENode *cameFrom; //for routing

-(NSMutableArray *)findRouteTo:(SPENode *)target;
-(NSMutableArray *)findRouteTo:(SPENode *)target via:(SPENode*)viaNode;
-(NSMutableArray *)findRouteTo:(SPENode *)target via:(SPENode*)viaNode via2:(SPENode*)viaNode2;

-(void)closeRoad;
-(void)openRoad;

@end
