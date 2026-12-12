//
//  SPELogView.m
//  Spedition
//
//  Created by Hanzzo on 2.4.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPELogView.h"

@implementation SPELogView

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self)
    {
        self.clipsToBounds = YES;
        self.backgroundColor = [[UIColor whiteColor] colorWithAlphaComponent:UI_LOG_ALPHA];
        self.layer.borderColor = [UIColor blackColor].CGColor;
        self.layer.borderWidth = 1.0;

        [self.labelContainer addSubview:self.messageLabel];

        [self addSubview:self.labelContainer];
    }
    return self;
}

-(UIView *)labelContainer
{
    if(!_labelContainer)
    {
        _labelContainer = [[UIView alloc] initWithFrame:self.bounds];
    }
    return _labelContainer;
}


-(UILabel *)messageLabel
{
    if(!_messageLabel)
    {
        _messageLabel = [[UILabel alloc] initWithFrame:self.labelContainer.bounds];
        _messageLabel.text = @"";
        [_messageLabel setFont:UI_CONTRACT_FONT10];
        [_messageLabel setTextAlignment:NSTextAlignmentCenter];
        [_messageLabel setTextColor:[UIColor blackColor]];

    }
    return _messageLabel;
}

//-(NSMutableArray *)logHistory
//{
//    if(!_logHistory) _logHistory = [[NSMutableArray alloc] init];
//    return _logHistory;
//}

-(NSMutableArray *)logQueue
{
    if(!_logQueue) _logQueue = [[NSMutableArray alloc] init];
    return _logQueue;
}


-(void)showMessage:(NSString *)message
{
    //if([self.lastMessage isEqualToString:message])
    //    return;

    //self.lastMessage = message;

    [self.logQueue addObject:message];

    //[self.logHistory addObject:message];

    if(!self.isAnimating)
    {
        [self doShowMessage:[self.logQueue objectAtIndex:0] withDelay:NO];
    }
}

-(void)doShowMessage:(NSString*)message withDelay:(BOOL)delay
{
    self.isAnimating = YES;

    CGRect upperHiddenRect = CGRectMake(
                                        self.messageLabel.frame.origin.x - self.labelContainer.bounds.size.width,
                                        self.messageLabel.frame.origin.y, // - self.labelContainer.bounds.size.height,
                                        self.messageLabel.frame.size.width,
                                        self.messageLabel.frame.size.height);

    CGRect visibleRect     = CGRectMake(
                                        self.messageLabel.frame.origin.x,
                                        self.messageLabel.frame.origin.y,
                                        self.messageLabel.frame.size.width,
                                        self.messageLabel.frame.size.height);

    CGRect lowerHiddenRect = CGRectMake(
                                        self.messageLabel.frame.origin.x + self.labelContainer.bounds.size.width,
                                        self.messageLabel.frame.origin.y, // + self.labelContainer.bounds.size.height,
                                        self.messageLabel.frame.size.width,
                                        self.messageLabel.frame.size.height);

    //slide away current label
    [UIView animateWithDuration:[self.messageLabel.text isEqualToString:@""]?0.01:UI_LOG_SLIDE_DURATION delay: delay? UI_LOG_SLIDE_DURATION/2:0.0 options:UIViewAnimationOptionCurveLinear animations:^{
        self.alpha = 1.0;
        self.messageLabel.frame = upperHiddenRect;
    } completion:^(BOOL finished) {

        //slide in new label
        self.messageLabel.frame = lowerHiddenRect;
        self.messageLabel.text = message;

        [UIView animateWithDuration:UI_LOG_SLIDE_DURATION delay:0.0 options:UIViewAnimationOptionCurveLinear animations:^{
            self.messageLabel.frame = visibleRect;
        } completion:^(BOOL finished) {

            [self.logQueue removeObject:message];
            if([self.logQueue count] > 0)
            {
                [self doShowMessage:[self.logQueue objectAtIndex:0] withDelay:YES];
            }
            else
            {
                self.isAnimating = NO;
            }
        }];
    }];

}

-(void)showMe
{
    [self showMeAfterDelay:0.0];

}

-(void)showMeAfterDelay:(CGFloat)delay
{
    self.hidden = NO;
    [UIView animateWithDuration:0.3 delay:delay options:UIViewAnimationOptionCurveLinear animations:^{
        self.alpha = 1.0;
    } completion:^(BOOL finished) {}];

}

-(void)hideMe
{
    [self hideMeAfterDelay:0.0];
}

-(void)hideMeAfterDelay:(CGFloat)delay
{
    [UIView animateWithDuration:0.3 delay:delay options:UIViewAnimationOptionCurveLinear animations:^{
        self.alpha = 0.0;
    } completion:^(BOOL finished) {
        self.hidden = YES;
        self.messageLabel.text = @"";
    }];
}

@end
