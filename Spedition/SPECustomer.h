//
//  SPECustomer.h
//  Spedition
//
//  Created by Hanzzo on 22.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface SPECustomer : NSObject <NSCoding>
@property NSString *name;

//determines how often this company issues contracts (1-100)
@property int lowerRange;
@property int upperRange;

- (instancetype)initWithName:(NSString *)name withLowerRange:(int)lower withUpperRange:(int)upper;
@end
