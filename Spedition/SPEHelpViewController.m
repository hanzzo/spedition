//
//  SPEHelpViewController.m
//  Spedition
//
//  Created by Hanzzo on 23.4.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPEHelpViewController.h"

#define HELP_FILENAME ((UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) ?  @"SpeditionHelp" : @"SpeditionHelp_iPhone")

@interface SPEHelpViewController ()

@property (weak, nonatomic) IBOutlet UIWebView *helpWebView;

@end

@implementation SPEHelpViewController
- (IBAction)dismiss:(id)sender
{
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)viewDidLoad
{
    [super viewDidLoad];

    NSString *path = [[NSBundle mainBundle] pathForResource:HELP_FILENAME ofType:@"htm"];
    NSURL *myURL = [NSURL fileURLWithPath:path];

    [self.helpWebView loadRequest:[NSURLRequest requestWithURL:myURL]];
}

@end
