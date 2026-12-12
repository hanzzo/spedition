//
//  SPECustomer.m
//  Spedition
//
//  Created by Hanzzo on 22.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPECustomer.h"

#define C_CUSTOMER_LOWER_RANGE  @"SPECustomer_lowerRange"
#define C_CUSTOMER_UPPER_RANGE  @"SPECustomer_upperRange"
#define C_CUSTOMER_NAME         @"SPECustomer_name"


@implementation SPECustomer

-(void)encodeWithCoder:(NSCoder *)aCoder
{
    [aCoder encodeInt:self.lowerRange forKey:C_CUSTOMER_LOWER_RANGE];
    [aCoder encodeInt:self.upperRange forKey:C_CUSTOMER_UPPER_RANGE];
    [aCoder encodeObject:self.name forKey:C_CUSTOMER_NAME];
}

-(id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super init];
    if(self)
    {
        self.lowerRange = [aDecoder decodeIntForKey:C_CUSTOMER_LOWER_RANGE];
        self.upperRange = [aDecoder decodeIntForKey:C_CUSTOMER_UPPER_RANGE];
        self.name = [aDecoder decodeObjectForKey:C_CUSTOMER_NAME];
    }
    return self;
}

- (instancetype)initWithName:(NSString *)name withLowerRange:(int)lower withUpperRange:(int)upper
{
    self.name = name;
    self.lowerRange = lower;
    self.upperRange = upper;

    return self;
}

@end
