

%%
%load('networks_par.mat')
load('eerl0_res.mat')
load('eerl2_res.mat')
load('eerl5_res.mat')
load('leach_res.mat')
%op_nodesL=op_peg';
%dead_nodesL=dead_nodes';
load('pegasis_res.mat')



figure(6)
E_rounds=[E_round2; E_round5; E_round0]';
plot(E_rounds,'Linewidth',2)
grid
xlabel('Rounds')
ylabel('Consumed Energy (J)')
legend('Quadratic-Reward EER-RL','Cosine-Reward EER-RL','EER-RL')
%plot(1:rnd,E_round0(1:rnd),'-b','Linewidth',2);
%hold
%plot(1:rnd,E_round2(1:rnd),'-r','Linewidth',2);
%plot(1:rnd,E_round5(1:rnd),'-g','Linewidth',2);
%%
figure(7)
dead_rnds=[dead_rnd2; dead_rnd5; dead_rnd0; dead_nodesL'; dead_nodes']';
plot(dead_rnds,'Linewidth',2)
grid
xlabel('Rounds')
ylabel('Dead Nodes')
legend('Quadratic-Reward EER-RL','Cosine-Reward EER-RL','EER-RL','LEACH','PEGASIS',Location='southeast')

%plot(1:rnd,dead_rnd0(1:rnd),'-b','Linewidth',2);
%hold
%plot(1:rnd,dead_rnd2(1:rnd),'-r','Linewidth',2);
%plot(1:rnd,dead_rnd5(1:rnd),'-g','Linewidth',2);


%%
figure(8)
op_nodes_rnds=[op_nodes_rnd2; op_nodes_rnd5; op_nodes_rnd0; op_nodesL'; op_nodes']';
plot(op_nodes_rnds,'Linewidth',2)
grid
legend('Quadratic-Reward EER-RL','Cosine-Reward EER-RL','EER-RL', 'LEACH','PEGASIS',Location='northeast')

xlabel('Rounds')
ylabel('Operating Nodes')
%legend('Quadratic-Reward EER-RL','Cosine-Reward EER-RL','EER-RL')


