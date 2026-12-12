//
//  SPEEnums.m
//  Spedition
//
//  Created by Hanzzo on 16.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPETools.h"


@implementation SPETools

+ (void)saveBestScoreTable:(NSArray*)table
{
    NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *documentsDirectory = [paths objectAtIndex:0];
    NSString *saveFile = [documentsDirectory stringByAppendingPathComponent:SAVE_FILENAME_BEST_SCORE];

    [NSKeyedArchiver archiveRootObject:table toFile:saveFile];
}

+ (NSArray*)loadBestScoreTable
{
    NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *documentsDirectory = [paths objectAtIndex:0];
    NSString *saveFile = [documentsDirectory stringByAppendingPathComponent:SAVE_FILENAME_BEST_SCORE];

    return [NSKeyedUnarchiver unarchiveObjectWithFile:saveFile];
}

+(void)saveGame:(SPEGameEngine*)game
{
    NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *documentsDirectory = [paths objectAtIndex:0];
    NSString *saveFile = [documentsDirectory stringByAppendingPathComponent:SAVE_FILENAME_GAMESTATE];

    if(game)
    {
        [NSKeyedArchiver archiveRootObject:game toFile:saveFile];
    }
    else
    {
        [[NSFileManager defaultManager] removeItemAtPath:saveFile error:nil]; //Fix #016
    }
}

+(void)saveGameSettings:(SPEGameSettings*)gameSettings
{
    NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *documentsDirectory = [paths objectAtIndex:0];
    NSString *saveFile = [documentsDirectory stringByAppendingPathComponent:SAVE_FILENAME_SETTINGS];

    if(gameSettings)
    {
        [NSKeyedArchiver archiveRootObject:gameSettings toFile:saveFile];
    }
    else
    {
        [[NSFileManager defaultManager] removeItemAtPath:saveFile error:nil];
    }
}

+(SPEGameEngine *)loadGame
{

    NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *documentsDirectory = [paths objectAtIndex:0];
    NSString *saveFile = [documentsDirectory stringByAppendingPathComponent:SAVE_FILENAME_GAMESTATE];
    return  [NSKeyedUnarchiver unarchiveObjectWithFile:saveFile];
}

+(SPEGameSettings *)loadGameSettings
{
    NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *documentsDirectory = [paths objectAtIndex:0];
    NSString *saveFile = [documentsDirectory stringByAppendingPathComponent:SAVE_FILENAME_SETTINGS];
    return  [NSKeyedUnarchiver unarchiveObjectWithFile:saveFile];
}

+(NSString *)getMoneyStringFromInt:(NSUInteger)money withCurrency:(CurrencyCode)currencyCode
{
    return [self getMoneyStringFromInt:money isAuction:NO withCurrency:currencyCode];
}

+(NSString *)getMoneyStringFromInt:(NSUInteger)money isAuction:(BOOL)auction withCurrency:(CurrencyCode)currencyCode
{
    if (money==0 && auction)
        return R_FREE;
    else
    {
        if(currencyCode == JPY) money *= 140;

        NSNumberFormatter *numberFormatter = [[NSNumberFormatter alloc] init];
        [numberFormatter setNumberStyle: NSNumberFormatterDecimalStyle];
        [numberFormatter setMaximumFractionDigits:0];
        [numberFormatter setUsesGroupingSeparator:YES];
        [numberFormatter setGroupingSeparator:@","];
        NSString* currencySymbol;
        switch (currencyCode) {
            case EUR:
                currencySymbol = @"€";
                break;
            case USD:
                currencySymbol = @"$";
                break;
            case JPY:
                currencySymbol = @"¥";
                break;
            default:
                currencySymbol = @"?";
                break;
        }
        return [NSString stringWithFormat:@"%@ %@", currencySymbol, [numberFormatter stringFromNumber:[NSNumber numberWithInteger:money]]];
    }
}

+ (NSString *)getCargoStringForCount:(NSUInteger)count
{
    return [self getCargoStringForCount:count includeWhite:NO];
}

+ (NSString *)getCargoStringForCount:(NSUInteger)count includeWhite:(BOOL)white
{
    NSMutableString *s = [[NSMutableString alloc] init];
    for(int x = 1; x <= GE_MAX_CONTRACT_UNITS; x++)
    {
        if(x <= count)
        {
            [s appendString:UI_CARGO_BLACK_CHAR];
        }
        else
        {
            [s appendString:UI_CARGO_WHITE_CHAR];
        }
    }
    return [NSString stringWithString:s];
}

+ (UIBezierPath *)getBezierPathForNodePath:(NSMutableArray *)path
{
    int a = 0;
    CGFloat xStart, yStart, xEnd, yEnd;
    UIBezierPath *retval = [[UIBezierPath alloc] init];

    for(SPENode *n in path)
    {
        if(a++ == 0)
        {
            xStart = n.xCoord;
            yStart = n.yCoord;
        }
        else
        {
            xEnd = n.xCoord;
            yEnd = n.yCoord;

            [retval moveToPoint:CGPointMake(xStart, yStart)];
            [retval addLineToPoint:CGPointMake(xEnd,yEnd)];

            xStart = xEnd;
            yStart = yEnd;
        }
    }
    
    return retval;
}


+ (UIBezierPath *)getBezierPathForNodePathInvertedCurved4:(NSMutableArray *)path
{
    if([path count] < 2) return nil;

    NSMutableArray *rev = [[[path reverseObjectEnumerator] allObjects] mutableCopy];
    UIBezierPath *retval = [[UIBezierPath alloc] init];
    CGPoint p1,p2,p3,midPoint1,midPoint2;

    for(int a = 0; a<[rev count]; a++)
    {
        p1 = CGPointMake(((SPENode *)[rev objectAtIndex:a]).xCoord,
                         ((SPENode *)[rev objectAtIndex:a]).yCoord);

        if(a<[rev count]-1) p2 = CGPointMake(((SPENode *)[rev objectAtIndex:a+1]).xCoord,
                                             ((SPENode *)[rev objectAtIndex:a+1]).yCoord);

        if(a<[rev count]-2) p3 = CGPointMake(((SPENode *)[rev objectAtIndex:a+2]).xCoord,
                                             ((SPENode *)[rev objectAtIndex:a+2]).yCoord);

        if(a<[rev count]-1) midPoint1 = CGPointMake((p1.x+p2.x)/2, (p1.y+p2.y)/2);

        if(a<[rev count]-2) midPoint2 = CGPointMake((p2.x+p3.x)/2, (p2.y+p3.y)/2);

        if(a==0)
        {
            [retval moveToPoint:p1];
            [retval addLineToPoint:midPoint1];
        }

        if(a<[rev count]-2)
        {
            [retval moveToPoint:midPoint1];
            [retval addQuadCurveToPoint:midPoint2 controlPoint:p2];
        }
        else
        {
            [retval moveToPoint:midPoint1];
            [retval addLineToPoint:p2];
            break;
        }
    }   
    
    return retval;
}


+ (UIBezierPath *)getBezierPathForNodePathInverted:(NSMutableArray *)path
{

    CGFloat xStart, yStart, xEnd, yEnd;
    UIBezierPath *retval = [[UIBezierPath alloc] init];
    retval.lineJoinStyle = kCGLineJoinRound;
    retval.lineWidth = 150;
    
    for(int a = (int)[path count]-1; a>=0; a--)
    {
        if(a == [path count]-1)
        {
            xStart = ((SPENode *)[path objectAtIndex:a]).xCoord;
            yStart = ((SPENode *)[path objectAtIndex:a]).yCoord;
        }
        else
        {
            xEnd = ((SPENode *)[path objectAtIndex:a]).xCoord;
            yEnd = ((SPENode *)[path objectAtIndex:a]).yCoord;

            [retval moveToPoint:CGPointMake(xStart, yStart)];
            [retval addLineToPoint:CGPointMake(xEnd,yEnd)];

            xStart = xEnd;
            yStart = yEnd;
        }
    }
    
    return retval;
}

+ (void)showToastInfoOnView:(UIView *)targetView withMessage:(NSString *)msg
{
    [self showToastAlertOnView:targetView withFrame:targetView.frame withMessage:msg justOverlay:YES isInfo:YES];
}

+ (void)showToastAlertOnView:(UIView *)targetView withMessage:(NSString *)msg
{
    [self showToastAlertOnView:targetView withFrame:targetView.frame withMessage:msg justOverlay:NO isInfo:NO];
}

+ (void)showToastAlertOnView:(UIView *)targetView withFrame:(CGRect)rect withMessage:(NSString *)msg
{
    [self showToastAlertOnView:targetView withFrame:rect withMessage:msg justOverlay:NO isInfo:NO];
}

+ (void)showToastAlertOnView:(UIView *)targetView withFrame:(CGRect)rect withMessage:(NSString *)msg justOverlay:(BOOL)overlay
{
    [self showToastAlertOnView:targetView withFrame:rect withMessage:msg justOverlay:overlay isInfo:NO];
}

+ (void)showToastAlertOnView:(UIView *)targetView withFrame:(CGRect)rect withMessage:(NSString *)msg justOverlay:(BOOL)overlay isInfo:(BOOL)info
{
    if(CGRectIsEmpty(rect)) // if frame is not given, set it somehow (in the center)
    {
        CGPoint viewCenter = targetView.center;
        CGFloat viewWidth = targetView.frame.size.width;
        rect = CGRectMake(viewCenter.x - viewWidth/4, viewCenter.y, viewWidth/2, 50);
    }

    CGRect orig = rect;

    UIView *alert = [[UIView alloc] initWithFrame:orig];
    alert.backgroundColor = info ? [UIColor blackColor] : [UIColor redColor];
    alert.opaque = NO;
    alert.layer.borderColor = [UIColor whiteColor].CGColor;
    alert.layer.borderWidth = UI_BOARD_BORDER_WIDTH;
    alert.alpha = 0.0;

    UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, orig.size.width, orig.size.height)];
    lbl.numberOfLines = 2;
    lbl.textAlignment = NSTextAlignmentCenter;
    lbl.textColor = [UIColor whiteColor];
    lbl.text = msg;
    lbl.font = UI_ALERT_FONT;
    [alert addSubview:lbl];
    [[targetView superview] addSubview:alert];

    if(overlay)
    {
        [UIView animateWithDuration:UI_TOAST_DURATION
                         animations:^{alert.alpha = 1;}
                         completion:^(BOOL finished){
                                [UIView animateWithDuration:UI_TOAST_DURATION
                                                      delay:UI_TOAST_DELAY
                                                    options:UIViewAnimationOptionTransitionNone
                                                 animations:^{alert.alpha = 0;}
                                                 completion:^(BOOL finished){[alert removeFromSuperview];}
                                ];}
        ];

    }
    else
    {
        [UIView animateWithDuration:UI_TOAST_DURATION
                         animations:^{targetView.alpha = 0;}
                         completion:^(BOOL finished){
                             [UIView animateWithDuration:UI_TOAST_DURATION
                                              animations:^{alert.alpha = 1;}
                                              completion:^(BOOL finished){
                                                  [UIView animateWithDuration:UI_TOAST_DURATION
                                                                        delay:UI_TOAST_DELAY
                                                                      options:UIViewAnimationOptionTransitionNone
                                                                   animations:^{alert.alpha = 0;}
                                                                   completion:^(BOOL finished){
                                                                       [UIView animateWithDuration:UI_TOAST_DURATION
                                                                                        animations:^{targetView.alpha = 1;}
                                                                                        completion:^(BOOL finished){[alert removeFromSuperview];}
                                                                        ];}
                                                   ];}
                              ];}
         ];
        
    }
}

@end
