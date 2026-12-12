//
//  SPEContractCard.m
//  Spedition
//
//  Created by Hanzzo on 16.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPEContractCard.h"

#define C_CONTRACT_FROM_NODE            @"SPECONTRACT_FROMNODE"
#define C_CONTRACT_TO_NODE              @"SPECONTRACT_TONODE"
#define C_CONTRACT_UNITS                @"SPECONTRACT_UNITS"
#define C_CONTRACT_ACTUAL_REWARD        @"SPECONTRACT_ACTUAL"
#define C_CONTRACT_MAX_REWARD           @"SPECONTRACT_MAX"
#define C_CONTRACT_IS_SOLD              @"SPECONTRACT_ISSOLD"
#define C_CONTRACT_IS_LOADED            @"SPECONTRACT_ISLOADED"
#define C_CONTRACT_IS_DELIVERED         @"SPECONTRACT_ISDELIVERED"
#define C_CONTRACT_CUSTOMER             @"SPECONTRACT_CUSTOMER"
#define C_CONTRACT_AGE                  @"SPECONTRACT_AGE"
#define C_CONTRACT_ROUNDS               @"SPECONTRACT_ROUNDS"


@implementation SPEContract

-(void)encodeWithCoder:(NSCoder *)aCoder
{
    [aCoder encodeObject:self.fromNode forKey:C_CONTRACT_FROM_NODE];
    [aCoder encodeObject:self.toNode forKey:C_CONTRACT_TO_NODE];
    [aCoder encodeInteger:self.units forKey:C_CONTRACT_UNITS];
    [aCoder encodeInteger:self.actualReward forKey:C_CONTRACT_ACTUAL_REWARD];
    [aCoder encodeInteger:self.maxReward forKey:C_CONTRACT_MAX_REWARD];
    [aCoder encodeBool:self.isSold forKey:C_CONTRACT_IS_SOLD];
    [aCoder encodeBool:self.isLoaded forKey:C_CONTRACT_IS_LOADED];
    [aCoder encodeBool:self.isDelivered forKey:C_CONTRACT_IS_DELIVERED];
    [aCoder encodeObject:self.customer forKey:C_CONTRACT_CUSTOMER];
    [aCoder encodeInteger:self.age forKey:C_CONTRACT_AGE];
    [aCoder encodeInteger:self.roundsLeft forKey:C_CONTRACT_ROUNDS];
}

-(id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super init];
    if(self)
    {
        self.fromNode = [aDecoder decodeObjectForKey:C_CONTRACT_FROM_NODE];
        self.toNode = [aDecoder decodeObjectForKey:C_CONTRACT_TO_NODE];
        self.units = [aDecoder decodeIntegerForKey:C_CONTRACT_UNITS];
        self.actualReward = [aDecoder decodeIntegerForKey:C_CONTRACT_ACTUAL_REWARD];
        self.maxReward = [aDecoder decodeIntegerForKey:C_CONTRACT_MAX_REWARD];
        self.isSold = [aDecoder decodeBoolForKey:C_CONTRACT_IS_SOLD];
        self.isLoaded = [aDecoder decodeBoolForKey:C_CONTRACT_IS_LOADED];
        self.isDelivered = [aDecoder decodeBoolForKey:C_CONTRACT_IS_DELIVERED];
        self.customer = [aDecoder decodeObjectForKey:C_CONTRACT_CUSTOMER];
        self.age = [aDecoder decodeIntegerForKey:C_CONTRACT_AGE];
        self.roundsLeft = [aDecoder decodeIntegerForKey:C_CONTRACT_ROUNDS];
    }
    return self;
}

-(NSString *)description
{
    return [NSString stringWithFormat:@"%@ --> %@ (Loaded:%d, Units:%lu)", self.fromNode.name, self.toNode.name, self.isLoaded, (unsigned long)self.units];
}

-(BOOL)isExpired
{
    return self.isSold && !self.isLoaded && self.roundsLeft == 0;
}

@end
