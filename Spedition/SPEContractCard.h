//
//  SPEContractCard.h
//  Spedition
//
//  Created by Hanzzo on 16.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "SPENode.h"
#import "SPECustomer.h"


@interface SPEContract : NSObject <NSCoding>
@property SPENode *fromNode;
@property SPENode *toNode;
@property NSUInteger units;
@property NSUInteger conditonRounds;
@property NSUInteger actualReward;
@property NSUInteger maxReward;
@property BOOL isSold;
@property BOOL isLoaded;
@property BOOL isDelivered;
@property (nonatomic) BOOL isExpired;
@property NSUInteger age;
@property NSInteger roundsLeft;
@property SPECustomer *customer;





@end
