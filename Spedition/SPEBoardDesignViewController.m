//
//  SPEBoardDesignViewController.m
//  Spedition
//
//  Created by Hanzzo on 20.2.2014.
//  Copyright (c) 2014 Barbora games. All rights reserved.
//

#import "SPEBoardDesignViewController.h"

@interface SPEBoardDesignViewController ()
@property (weak, nonatomic) IBOutlet UIScrollView *designScrollView;
@property (nonatomic) SPENode *firstNodeSelected;
@end

@implementation SPEBoardDesignViewController

- (SPEMapView *)map
{
    if(!_map) _map = [[SPEMapView alloc] initWithFrame:CGRectMake(0, 0, MAP_WIDTH, MAP_HEIGHT) withMapType:self.game.mapType];
    return _map;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    [self prepareBoard];
}

- (void)prepareBoard
{
    //--------------repare scroll view--------------
    self.designScrollView.contentSize = CGSizeMake(MAP_WIDTH,MAP_HEIGHT);
    self.designScrollView.minimumZoomScale = 0.25;
    self.designScrollView.maximumZoomScale = 0.75;
    self.designScrollView.bounces = NO;
    self.designScrollView.bouncesZoom = NO;
    //self.boardScrollView.delegate = self;

    //--------------add nodes to map--------------
    self.map.nodes = self.game.nodes;

    //--------------draw lines--------------
    [self.map drawLinesLayer];

    //--------------draw nodes--------------
    for (SPENode *n  in [self.game.nodes allValues])
    {
        SPENodeView *nodeView = [[SPENodeView alloc] initWithNode:n ];

        UITapGestureRecognizer *tapNode = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapNode:)];
        [nodeView addGestureRecognizer:tapNode];

        UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(moveNode:)];
        [nodeView addGestureRecognizer:pan];

        [self.map addSubview:nodeView];
    }

    //    for (SPENode *n  in [self.game.nodes allValues])
    //    {
    //        SPENodeView *nv = [[SPENodeView alloc] initWithNode:n ];
    //        UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(moveNode:)];
    //        [nv addGestureRecognizer:pan];
    //        [self.map addSubview:nv];
    //    }

    //--------------add map to scrollview--------------
    [self.designScrollView addSubview:self.map];

    self.designScrollView.zoomScale = MAP_INITIAL_ZOOMSCALE;

//    //settings button
//    CGRect rectB ;
//    rectB = CGRectMake(0, self.view.frame.size.height-35, 140, 30);
//    UIButton *settingsButton = [[UIButton alloc] initWithFrame:rectB];
//    [settingsButton setTitle:R_QUIT forState:UIControlStateNormal];
//    settingsButton.titleLabel.font = UI_CONTRACT_FONT20;
//    UITapGestureRecognizer *tapSettings = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapInGameSettings)];
//    [settingsButton addGestureRecognizer:tapSettings];
//    [self.view addSubview:settingsButton];
//    //------------------------------------------------------------


    //add printout button
    CGRect rectB = CGRectMake(800, 550, 100, 15);
    UIButton *print = [[UIButton alloc] initWithFrame:rectB];
    [print setTitle:@"Printout" forState:UIControlStateNormal];
    print.backgroundColor = [UIColor redColor];
    print.alpha = 0.5;
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapButton:)];
    [print addGestureRecognizer:tap];
    [self.view addSubview:print];


    
    
}




-(void) moveNode:(UIPanGestureRecognizer *)gr
{
    CGPoint p = [gr translationInView:self.view];

    SPENodeView *nv = (SPENodeView *)gr.view;
    nv.node.xCoord += p.x;
    nv.node.yCoord += p.y;
    nv.tag = TAG_MOVEDNODE;

    CGRect recognizerFrame = gr.view.frame;
    recognizerFrame.origin.x += p.x;
    recognizerFrame.origin.y += p.y;

    gr.view.frame = recognizerFrame;


    //NSLog(@"new: x=%f, y=%f", nv.node.xCoord,nv.node.yCoord);
    //NSLog(@"frame x=%f y=%f",gr.view.frame.origin.x, gr.view.frame.origin.y);

    [gr setTranslation:CGPointMake(0, 0) inView:self.view];

    [self updateLines];

}

-(void)tapNode:(UITapGestureRecognizer *)gr
{


    SPENodeView *nv = (SPENodeView *)gr.view;
    //NSLog(@"%@", nv.node.name);
    //define connections:
    if(!self.firstNodeSelected)
    {
        self.firstNodeSelected = nv.node;
    }
    else
    {
        NSMutableArray *adj1 = [[NSMutableArray alloc] initWithArray: self.firstNodeSelected.adjNodes];
        if([adj1 containsObject:nv.node])
            [adj1 removeObject:nv.node];
        else
            [adj1 addObject:nv.node];
        self.firstNodeSelected.adjNodes = [adj1 copy];

        NSMutableArray *adj2 = [[NSMutableArray alloc] initWithArray: nv.node.adjNodes];
        if([adj2 containsObject:self.firstNodeSelected])
            [adj2 removeObject:self.firstNodeSelected];
        else
            [adj2 addObject:self.firstNodeSelected];
        nv.node.adjNodes = [adj2 copy];

        self.firstNodeSelected = nil;

        [self updateLines];
    }
     


}

-(void)updateLines
{
    [self.map.layerRoad removeFromSuperlayer];
    [self.map.layerRoadInner removeFromSuperlayer];
    [self.map drawLinesLayer];

}
- (void)tapButton:(UITapGestureRecognizer *)gr
{

    [SPETools showToastAlertOnView:self.view withMessage:@"NODES DUMPED TO CONSOLE!"];

    //format for dump:

    //[[SPENode alloc] initCityWithId:@"BEO" withName:R_Belgrade withXCoord:2287.500000 withYCoord:2068.500000],

    //((SPENode *) retNodes[@"BEO"]).adjNodes = @[retNodes[@"16"],retNodes[@"14"],retNodes[@"55"]];



    //NSLog(@"// ************************** design mode ********************************************");
    for (SPENodeView *nv in [self.map subviews])
    {
        if([nv isKindOfClass:[SPENodeView class]])
        {

            //if(nv.tag == TAG_MOVEDNODE){
            if(nv.node.isCity)
            {

                //NSLog(@"[[SPENode alloc] initCityWithId:@\"%@\" withName:%@%@ withXCoord:%f withYCoord:%f],", nv.node.nodeId, @"R_", nv.node.name, nv.frame.origin.x, nv.frame.origin.y);
                //NSLog(@"[[SPENode alloc] initCityWithId:@\"%@\" withName:@\"%@\" withXCoord:%f withYCoord:%f],", nv.node.nodeId,  nv.node.name, nv.frame.origin.x, nv.frame.origin.y);


            }
            else
            {
                //NSLog(@"[[SPENode alloc] initRoadWithId:@\"%@\" withXCoord:%f withYCoord:%f],", nv.node.nodeId, nv.frame.origin.x-15+7, nv.frame.origin.y-15+7);
                //NSLog(@"[[SPENode alloc] initRoadWithId:@\"%@\" withXCoord:%f withYCoord:%f],", nv.node.nodeId, nv.frame.origin.x-15+7+8, nv.frame.origin.y-15+7+8);
            }
        //}
        }
    }


    //connections:
    //"BEO"]).adjNodes = @[retNodes[@"16"],retNodes[@"14"],retNodes[@"55"]];
    for(SPENode *n in [self.game.nodes allValues])
    {
        NSMutableString *adjs = [[NSMutableString alloc] init];

        if(n.adjNodes.count!=0)
        {
            [adjs appendString: @"((SPENode *) retNodes[@\""];
            [adjs appendString:n.nodeId];
            [adjs appendString:@"\"]).adjNodes = @["];

            for(int a = 0; a < n.adjNodes.count; a++)
            {
                if(a!=0) [adjs appendString:@","];
                [adjs appendString:@"retNodes[@\""];
                [adjs appendString: ((SPENode *)n.adjNodes[a]).nodeId];
                [adjs appendString:@"\"]"];
            }
            [adjs appendString:@"];"];
            
            //NSLog(@"%@", adjs);
        }
    }

    
}



@end
